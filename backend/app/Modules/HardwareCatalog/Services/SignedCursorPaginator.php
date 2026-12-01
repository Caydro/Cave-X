<?php

namespace App\Modules\HardwareCatalog\Services;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Collection;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use JsonException;

class SignedCursorPaginator
{
    public const DEFAULT_LIMIT = 20;

    public const MAX_LIMIT = 50;

    /**
     * Keyset paginate an Eloquent query using an HMAC-SHA256 signed opaque cursor.
     *
     * @return array{
     *     items: Collection<int, Model>,
     *     meta: array{
     *         next_cursor: string|null,
     *         prev_cursor: string|null,
     *         has_more: bool,
     *         limit: int
     *     }
     * }
     */
    public function paginate(
        Builder $query,
        ?string $cursor = null,
        int $limit = self::DEFAULT_LIMIT,
        string $sortColumn = 'id',
        string $sortDirection = 'desc',
        string $idColumn = 'id',
    ): array {
        $limit = $this->normalizeLimit($limit);
        $sortDirection = strtolower($sortDirection) === 'asc' ? 'asc' : 'desc';

        $decoded = null;
        $isBackward = false;

        if ($cursor !== null && $cursor !== '') {
            $decoded = $this->decodeCursor($cursor);
            $isBackward = ($decoded['dir'] ?? 'next') === 'prev';
        }

        $effectiveDirection = $isBackward
            ? ($sortDirection === 'asc' ? 'desc' : 'asc')
            : $sortDirection;

        if ($decoded !== null) {
            $this->applyKeysetConstraint(
                $query,
                $sortColumn,
                $idColumn,
                $effectiveDirection,
                $decoded['sort_value'],
                $decoded['id'],
            );
        }

        $query->orderBy($sortColumn, $effectiveDirection);
        if ($sortColumn !== $idColumn) {
            $query->orderBy($idColumn, $effectiveDirection);
        }

        $rows = $query->limit($limit + 1)->get();
        $hasExtra = $rows->count() > $limit;
        $items = $hasExtra ? $rows->slice(0, $limit)->values() : $rows->values();

        if ($isBackward) {
            $items = $items->reverse()->values();
        }

        $sortField = Str::afterLast($sortColumn, '.');
        $idField = Str::afterLast($idColumn, '.');

        if ($isBackward) {
            $hasMore = $items->isNotEmpty();
            $nextCursor = $items->isNotEmpty()
                ? $this->encodeItemCursor($items->last(), $sortField, $idField, 'next')
                : null;
            $prevCursor = $hasExtra && $items->isNotEmpty()
                ? $this->encodeItemCursor($items->first(), $sortField, $idField, 'prev')
                : null;
        } else {
            $hasMore = $hasExtra;
            $nextCursor = $hasMore && $items->isNotEmpty()
                ? $this->encodeItemCursor($items->last(), $sortField, $idField, 'next')
                : null;
            $prevCursor = $decoded !== null && $items->isNotEmpty()
                ? $this->encodeItemCursor($items->first(), $sortField, $idField, 'prev')
                : null;
        }

        return [
            'items' => $items,
            'meta' => [
                'next_cursor' => $nextCursor,
                'prev_cursor' => $prevCursor,
                'has_more' => $hasMore,
                'limit' => $limit,
            ],
        ];
    }

    public function encodeCursor(mixed $sortValue, int|string $id, string $direction = 'next'): string
    {
        $payload = json_encode([
            'sort_value' => $sortValue,
            'id' => $id,
            'dir' => $direction === 'prev' ? 'prev' : 'next',
        ], JSON_THROW_ON_ERROR);

        $encodedPayload = $this->base64UrlEncode($payload);
        $signature = $this->base64UrlEncode(
            hash_hmac('sha256', $encodedPayload, $this->signingKey(), true)
        );

        return "{$encodedPayload}.{$signature}";
    }

    /**
     * @return array{sort_value: mixed, id: int|string, dir: string}
     *
     * @throws ValidationException
     */
    public function decodeCursor(string $cursor): array
    {
        $parts = explode('.', $cursor);
        if (count($parts) !== 2 || $parts[0] === '' || $parts[1] === '') {
            throw $this->invalidCursorException();
        }

        [$encodedPayload, $providedSignature] = $parts;

        $expectedSignature = $this->base64UrlEncode(
            hash_hmac('sha256', $encodedPayload, $this->signingKey(), true)
        );

        if (! hash_equals($expectedSignature, $providedSignature)) {
            throw $this->invalidCursorException();
        }

        $json = $this->base64UrlDecode($encodedPayload);
        if ($json === false) {
            throw $this->invalidCursorException();
        }

        try {
            $data = json_decode($json, true, 512, JSON_THROW_ON_ERROR);
        } catch (JsonException) {
            throw $this->invalidCursorException();
        }

        if (
            ! is_array($data)
            || ! array_key_exists('sort_value', $data)
            || ! isset($data['id'])
            || (! is_int($data['id']) && ! is_string($data['id']))
        ) {
            throw $this->invalidCursorException();
        }

        $dir = $data['dir'] ?? 'next';
        if (! in_array($dir, ['next', 'prev'], true)) {
            throw $this->invalidCursorException();
        }

        return [
            'sort_value' => $data['sort_value'],
            'id' => $data['id'],
            'dir' => $dir,
        ];
    }

    private function applyKeysetConstraint(
        Builder $query,
        string $sortColumn,
        string $idColumn,
        string $direction,
        mixed $sortValue,
        int|string $id,
    ): void {
        $operator = $direction === 'asc' ? '>' : '<';

        if ($sortColumn === $idColumn) {
            $query->where($idColumn, $operator, $id);

            return;
        }

        if ($sortValue === null) {
            if ($direction === 'desc') {
                $query->where(function (Builder $q) use ($sortColumn, $idColumn, $operator, $id) {
                    $q->whereNull($sortColumn)->where($idColumn, $operator, $id);
                });
            } else {
                $query->where(function (Builder $q) use ($sortColumn, $idColumn, $operator, $id) {
                    $q->whereNotNull($sortColumn)
                        ->orWhere(function (Builder $inner) use ($sortColumn, $idColumn, $operator, $id) {
                            $inner->whereNull($sortColumn)->where($idColumn, $operator, $id);
                        });
                });
            }

            return;
        }

        $query->where(function (Builder $q) use ($sortColumn, $idColumn, $operator, $sortValue, $id, $direction) {
            $q->where($sortColumn, $operator, $sortValue)
                ->orWhere(function (Builder $tie) use ($sortColumn, $idColumn, $operator, $sortValue, $id) {
                    $tie->where($sortColumn, '=', $sortValue)
                        ->where($idColumn, $operator, $id);
                });

            if ($direction === 'desc') {
                $q->orWhereNull($sortColumn);
            }
        });
    }

    private function encodeItemCursor(Model $item, string $sortField, string $idField, string $direction): string
    {
        return $this->encodeCursor(
            $item->getAttribute($sortField),
            $item->getAttribute($idField),
            $direction,
        );
    }

    private function normalizeLimit(int $limit): int
    {
        if ($limit < 1) {
            return self::DEFAULT_LIMIT;
        }

        return min($limit, self::MAX_LIMIT);
    }

    private function signingKey(): string
    {
        $key = (string) config('app.key');
        if ($key === '') {
            throw new \RuntimeException('Application key is not configured for cursor signing.');
        }

        if (str_starts_with($key, 'base64:')) {
            $decoded = base64_decode(substr($key, 7), true);
            if ($decoded !== false) {
                return $decoded;
            }
        }

        return $key;
    }

    private function base64UrlEncode(string $data): string
    {
        return rtrim(strtr(base64_encode($data), '+/', '-_'), '=');
    }

    private function base64UrlDecode(string $data): string|false
    {
        $remainder = strlen($data) % 4;
        if ($remainder > 0) {
            $data .= str_repeat('=', 4 - $remainder);
        }

        return base64_decode(strtr($data, '-_', '+/'), true);
    }

    private function invalidCursorException(): ValidationException
    {
        return ValidationException::withMessages([
            'cursor' => ['Invalid or tampered pagination cursor.'],
        ]);
    }
}

<?php

namespace App\Modules\HardwareCatalog\Search;

use App\Modules\HardwareCatalog\Contracts\HardwareSearchInterface;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Services\SignedCursorPaginator;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Http;
use Throwable;

class MeilisearchDriver implements HardwareSearchInterface
{
    public function __construct(
        private readonly MysqlFullTextSearchDriver $fallbackDriver,
        private readonly SignedCursorPaginator $paginator,
    ) {}

    public function search(
        string $query,
        ?string $typeCode = null,
        ?string $cursor = null,
        int $limit = SignedCursorPaginator::DEFAULT_LIMIT,
    ): array {
        $term = trim($query);
        $normalizedLimit = max(1, min($limit, SignedCursorPaginator::MAX_LIMIT));

        if ($term === '') {
            return [
                'items' => new Collection,
                'meta' => [
                    'next_cursor' => null,
                    'prev_cursor' => null,
                    'has_more' => false,
                    'limit' => $normalizedLimit,
                ],
            ];
        }

        $host = rtrim((string) config('hkb.meilisearch.host', ''), '/');
        $index = (string) config('hkb.meilisearch.index', 'hardware_components');
        $key = config('hkb.meilisearch.key');

        if ($host === '') {
            return $this->fallbackDriver->search($query, $typeCode, $cursor, $normalizedLimit);
        }

        $offset = $this->decodeOffsetCursor($cursor);

        $payload = [
            'q' => $term,
            'limit' => $normalizedLimit + 1,
            'offset' => $offset,
        ];

        if ($typeCode !== null && $typeCode !== '') {
            $payload['filter'] = sprintf('type_code = "%s"', addslashes($typeCode));
        }

        try {
            $request = Http::timeout(3)->acceptJson();
            if (is_string($key) && $key !== '') {
                $request = $request->withToken($key);
            }

            $response = $request->post("{$host}/indexes/{$index}/search", $payload);
            if (! $response->successful()) {
                return $this->fallbackDriver->search($query, $typeCode, $cursor, $normalizedLimit);
            }

            $hits = $response->json('hits', []);
            if (! is_array($hits)) {
                return $this->fallbackDriver->search($query, $typeCode, $cursor, $normalizedLimit);
            }

            $hasMore = count($hits) > $normalizedLimit;
            $slicedHits = array_slice($hits, 0, $normalizedLimit);
            $hitIds = array_values(array_filter(array_map(
                fn ($hit): int => is_array($hit) ? (int) ($hit['id'] ?? 0) : 0,
                $slicedHits
            )));

            if ($hitIds === []) {
                return [
                    'items' => new Collection,
                    'meta' => [
                        'next_cursor' => null,
                        'prev_cursor' => $offset > 0 ? $this->encodeOffsetCursor(max(0, $offset - $normalizedLimit)) : null,
                        'has_more' => false,
                        'limit' => $normalizedLimit,
                    ],
                ];
            }

            $components = HardwareComponent::query()
                ->whereIn('id', $hitIds)
                ->get()
                ->keyBy('id');

            $ordered = new Collection;
            foreach ($hitIds as $id) {
                $item = $components->get($id);
                if ($item) {
                    $ordered->push($item);
                }
            }

            return [
                'items' => $ordered,
                'meta' => [
                    'next_cursor' => $hasMore ? $this->encodeOffsetCursor($offset + $normalizedLimit) : null,
                    'prev_cursor' => $offset > 0 ? $this->encodeOffsetCursor(max(0, $offset - $normalizedLimit)) : null,
                    'has_more' => $hasMore,
                    'limit' => $normalizedLimit,
                ],
            ];
        } catch (Throwable) {
            return $this->fallbackDriver->search($query, $typeCode, $cursor, $normalizedLimit);
        }
    }

    private function encodeOffsetCursor(int $offset): string
    {
        return $this->paginator->encodeCursor($offset, $offset, 'next');
    }

    private function decodeOffsetCursor(?string $cursor): int
    {
        if ($cursor === null || $cursor === '') {
            return 0;
        }

        try {
            $decoded = $this->paginator->decodeCursor($cursor);

            return max(0, (int) ($decoded['sort_value'] ?? 0));
        } catch (Throwable) {
            return 0;
        }
    }
}

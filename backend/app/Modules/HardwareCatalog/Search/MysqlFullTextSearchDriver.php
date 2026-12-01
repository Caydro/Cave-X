<?php

namespace App\Modules\HardwareCatalog\Search;

use App\Modules\HardwareCatalog\Contracts\HardwareSearchInterface;
use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Services\SignedCursorPaginator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Cache;

class MysqlFullTextSearchDriver implements HardwareSearchInterface
{
    public function __construct(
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

        $builder = HardwareComponent::query()->select([
            'id',
            'type_id',
            'manufacturer_id',
            'family',
            'model',
            'display_name',
            'slug',
            'segment',
            'release_year',
            'msrp_usd_cents',
            'image_path',
            'list_summary_json',
            'completeness_score',
            'data_status',
        ]);

        if ($typeCode !== null && $typeCode !== '') {
            $typeId = $this->resolveTypeId($typeCode);
            if ($typeId === null) {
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
            $builder->where('type_id', $typeId);
        }

        $driver = $builder->getConnection()->getDriverName();

        if ($driver === 'sqlite') {
            $this->applyLikeSearch($builder, $term);
        } else {
            $this->applyFullTextSearch($builder, $term);
        }

        return $this->paginator->paginate(
            query: $builder,
            cursor: $cursor,
            limit: $normalizedLimit,
            sortColumn: 'release_year',
            sortDirection: 'desc',
            idColumn: 'id',
        );
    }

    private function applyFullTextSearch(Builder $builder, string $term): void
    {
        $booleanQuery = $this->toBooleanFullTextQuery($term);

        if ($booleanQuery === '') {
            $this->applyLikeSearch($builder, $term);

            return;
        }

        $like = '%'.$this->escapeLike($term).'%';

        $builder->where(function (Builder $q) use ($booleanQuery, $like): void {
            $q->whereRaw('MATCH(display_name, family, model) AGAINST(? IN BOOLEAN MODE)', [$booleanQuery])
                ->orWhereExists(function ($sub) use ($booleanQuery): void {
                    $sub->selectRaw('1')
                        ->from('component_aliases')
                        ->whereColumn('component_aliases.component_id', 'hardware_components.id')
                        ->whereRaw('MATCH(alias) AGAINST(? IN BOOLEAN MODE)', [$booleanQuery]);
                })
                ->orWhere('model', 'LIKE', $like);
        });
    }

    private function applyLikeSearch(Builder $builder, string $term): void
    {
        $like = '%'.$this->escapeLike($term).'%';

        $builder->where(function (Builder $q) use ($like): void {
            $q->where('display_name', 'LIKE', $like)
                ->orWhere('family', 'LIKE', $like)
                ->orWhere('model', 'LIKE', $like)
                ->orWhere('codename', 'LIKE', $like)
                ->orWhereExists(function ($sub) use ($like): void {
                    $sub->selectRaw('1')
                        ->from('component_aliases')
                        ->whereColumn('component_aliases.component_id', 'hardware_components.id')
                        ->where('alias', 'LIKE', $like);
                });
        });
    }

    private function toBooleanFullTextQuery(string $term): string
    {
        $tokens = preg_split('/\s+/', $term, -1, PREG_SPLIT_NO_EMPTY) ?: [];
        $booleanTokens = [];

        foreach ($tokens as $token) {
            $clean = preg_replace('/[^\p{L}\p{N}_-]+/u', '', $token) ?? '';
            if ($clean === '') {
                continue;
            }
            $booleanTokens[] = '+'.$clean.'*';
        }

        return implode(' ', $booleanTokens);
    }

    private function escapeLike(string $value): string
    {
        return str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], $value);
    }

    private function resolveTypeId(string $typeCode): ?int
    {
        $map = Cache::remember('hkb:type_code_id_map', now()->addMinutes(15), function (): array {
            return ComponentType::query()
                ->pluck('id', 'code')
                ->map(fn ($id): int => (int) $id)
                ->all();
        });

        return $map[$typeCode] ?? null;
    }
}

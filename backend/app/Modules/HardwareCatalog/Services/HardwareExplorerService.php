<?php

namespace App\Modules\HardwareCatalog\Services;

use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\StoreProductHardwareLink;
use App\Modules\Scoring\Models\ComponentScore;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

class HardwareExplorerService
{
    private const LIST_COLUMNS = [
        'hardware_components.id',
        'hardware_components.type_id',
        'hardware_components.manufacturer_id',
        'hardware_components.family',
        'hardware_components.model',
        'hardware_components.display_name',
        'hardware_components.slug',
        'hardware_components.segment',
        'hardware_components.release_year',
        'hardware_components.msrp_usd_cents',
        'hardware_components.image_path',
        'hardware_components.list_summary_json',
        'hardware_components.completeness_score',
        'hardware_components.data_status',
    ];

    private const FACET_SPEC_COLUMNS = [
        'cpu' => ['socket', 'cores'],
        'gpu' => ['vram_gb', 'vram_type'],
        'motherboard' => ['socket', 'chipset', 'form_factor', 'memory_type'],
        'ram' => ['type', 'capacity_gb', 'speed_mts', 'form_factor'],
        'storage' => ['kind', 'interface', 'capacity_gb'],
        'psu' => ['wattage', 'efficiency_rating', 'modular', 'form_factor'],
        'case' => ['max_gpu_length_mm', 'max_cooler_height_mm'],
        'cooler' => ['kind', 'tdp_rating_w'],
        'monitor' => ['resolution', 'refresh_hz', 'panel_type', 'size_in'],
    ];

    public function __construct(
        private readonly SignedCursorPaginator $paginator,
    ) {}

    /**
     * Get all component types with their active component counts (cached).
     *
     * @return array<int, array{id: int, code: string, name_en: string, name_ar: string, count: int}>
     */
    public function getTypesWithCounts(): array
    {
        return Cache::remember('hkb:explorer:types_with_counts', now()->addMinutes(10), function (): array {
            $counts = DB::table('hardware_components')
                ->selectRaw('type_id, COUNT(*) as total')
                ->whereNull('deleted_at')
                ->groupBy('type_id')
                ->pluck('total', 'type_id');

            return ComponentType::query()
                ->orderBy('id')
                ->get(['id', 'code', 'name_en', 'name_ar'])
                ->map(fn (ComponentType $type): array => [
                    'id' => (int) $type->id,
                    'code' => $type->code,
                    'name_en' => $type->name_en,
                    'name_ar' => $type->name_ar,
                    'count' => (int) ($counts[$type->id] ?? 0),
                ])
                ->all();
        });
    }

    /**
     * List hardware components by type with optional filters, sort, and signed cursor pagination.
     *
     * Uses a zero-join read from hardware_components.list_summary_json when no typed spec filter is active,
     * and joins the typed spec table (with denormalized release_year/manufacturer_id) when spec filters are active.
     *
     * @param  array<string, mixed>  $filters
     * @return array{
     *     type: array{id: int, code: string, name_en: string, name_ar: string},
     *     items: array<int, array<string, mixed>>,
     *     meta: array{next_cursor: string|null, prev_cursor: string|null, has_more: bool, limit: int}
     * }
     */
    public function listByType(
        string $typeCode,
        array $filters = [],
        ?string $cursor = null,
        int $limit = SignedCursorPaginator::DEFAULT_LIMIT,
        string $sort = 'newest',
    ): array {
        $type = $this->resolveType($typeCode);
        $specFilters = $this->extractActiveSpecFilters($typeCode, $filters);

        $query = HardwareComponent::query()
            ->select(self::LIST_COLUMNS)
            ->where('hardware_components.type_id', $type['id']);

        if ($specFilters === []) {
            $this->applyBaseFilters($query, $filters, 'hardware_components');
        } else {
            $this->applyTypedSpecFilters($query, $typeCode, $filters, $specFilters);
        }

        [$sortColumn, $sortDirection] = $this->resolveSort($sort);

        $page = $this->paginator->paginate(
            query: $query,
            cursor: $cursor,
            limit: $limit,
            sortColumn: $sortColumn,
            sortDirection: $sortDirection,
            idColumn: 'hardware_components.id',
        );

        return [
            'type' => $type,
            'items' => $page['items']->map(fn (HardwareComponent $item): array => $this->formatListItem($item, $type['code']))->all(),
            'meta' => $page['meta'],
        ];
    }

    /**
     * Get full hardware component detail by type code and slug.
     *
     * @return array<string, mixed>
     */
    public function getDetailBySlug(string $typeCode, string $slug): array
    {
        $type = $this->resolveType($typeCode);

        $relations = [
            'type:id,code,name_en,name_ar',
            'manufacturer:id,name,slug,website,logo_path',
            'source:id,name,type,url',
            'predecessor:id,type_id,display_name,slug,release_year,image_path,list_summary_json',
            'predecessor.type:id,code',
            'successor:id,type_id,display_name,slug,release_year,image_path,list_summary_json',
            'successor.type:id,code',
            'scores' => fn ($q) => $q->with('source:id,name,type')->orderBy('id'),
            'aliases:id,component_id,alias',
            'storeLinks' => fn ($q) => $q
                ->with([
                    'storeProduct' => fn ($pq) => $pq
                        ->where('is_active', true)
                        ->with(['inventory', 'primaryImage']),
                ])
                ->orderByDesc('is_primary')
                ->orderBy('id'),
        ];

        $specRelation = HardwareComponent::TYPE_SPEC_RELATIONS[$typeCode] ?? null;
        if ($specRelation !== null) {
            $relations[] = $specRelation;
        }

        $component = HardwareComponent::query()
            ->with($relations)
            ->where('type_id', $type['id'])
            ->where('slug', $slug)
            ->first();

        if (! $component) {
            throw (new ModelNotFoundException)->setModel(HardwareComponent::class, [$slug]);
        }

        $typedSpec = $specRelation !== null ? $component->getRelation($specRelation) : null;
        $specs = $this->extractFullSpecs($typedSpec, $component->specs_json);

        $storeLinks = $component->storeLinks
            ->filter(fn (StoreProductHardwareLink $link): bool => $link->storeProduct !== null)
            ->map(function (StoreProductHardwareLink $link): array {
                $product = $link->storeProduct;
                $inventory = $product->inventory;
                $availableStock = $inventory ? max(0, (int) $inventory->quantity_on_hand - (int) $inventory->quantity_reserved) : 0;
                $effectivePrice = $product->sale_price_piastres ?? $product->base_price_piastres;

                return [
                    'id' => (int) $link->id,
                    'store_product_id' => (int) $link->store_product_id,
                    'is_primary' => (bool) $link->is_primary,
                    'notes' => $link->notes,
                    'product' => [
                        'id' => (int) $product->id,
                        'uuid' => $product->uuid,
                        'slug' => $product->slug,
                        'name_en' => $product->name_en,
                        'name_ar' => $product->name_ar,
                        'base_price_piastres' => (int) $product->base_price_piastres,
                        'sale_price_piastres' => $product->sale_price_piastres !== null ? (int) $product->sale_price_piastres : null,
                        'effective_price_piastres' => (int) $effectivePrice,
                        'in_stock' => $availableStock > 0,
                        'available_stock' => $availableStock,
                        'stock_status' => $inventory?->stock_status ?? 'out_of_stock',
                        'image_url' => $product->primaryImage?->image_url ?? null,
                    ],
                ];
            })
            ->values()
            ->all();

        $similar = $this->getSimilar((int) $component->id, null, 6);

        return [
            'id' => (int) $component->id,
            'type' => $type,
            'manufacturer' => $component->manufacturer ? [
                'id' => (int) $component->manufacturer->id,
                'name' => $component->manufacturer->name,
                'slug' => $component->manufacturer->slug,
                'website' => $component->manufacturer->website,
                'logo_path' => $component->manufacturer->logo_path,
            ] : null,
            'family' => $component->family,
            'model' => $component->model,
            'display_name' => $component->display_name,
            'slug' => $component->slug,
            'codename' => $component->codename,
            'architecture' => $component->architecture,
            'segment' => $component->segment,
            'release_date' => $component->release_date?->toDateString(),
            'release_year' => $component->release_year !== null ? (int) $component->release_year : null,
            'msrp_usd_cents' => $component->msrp_usd_cents !== null ? (int) $component->msrp_usd_cents : null,
            'image_path' => $component->image_path,
            'completeness_score' => (int) $component->completeness_score,
            'data_status' => $component->data_status,
            'verified_at' => $component->verified_at?->toIso8601String(),
            'source' => $component->source ? [
                'id' => (int) $component->source->id,
                'name' => $component->source->name,
                'type' => $component->source->type,
                'url' => $component->source->url,
            ] : null,
            'list_summary' => $component->list_summary_json ?? ['specs' => [], 'headline_score' => null],
            'specs' => $specs,
            'scores' => $component->scores->map(fn (ComponentScore $score): array => [
                'metric_key' => $score->metric_key,
                'raw_value' => $score->raw_value,
                'normalized_score' => $score->normalized_score,
                'confidence' => $score->confidence,
                'scoring_version' => (int) $score->scoring_version,
                'source' => $score->source ? [
                    'id' => (int) $score->source->id,
                    'name' => $score->source->name,
                    'type' => $score->source->type,
                ] : null,
            ])->values()->all(),
            'predecessor' => $this->formatRelatedLink($component->predecessor),
            'successor' => $this->formatRelatedLink($component->successor),
            'aliases' => $component->aliases->pluck('alias')->values()->all(),
            'store_links' => $storeLinks,
            'similar' => $similar['items'],
        ];
    }

    /**
     * Get similar hardware components by component ID with signed cursor pagination.
     *
     * @return array{
     *     items: array<int, array<string, mixed>>,
     *     meta: array{next_cursor: string|null, prev_cursor: string|null, has_more: bool, limit: int}
     * }
     */
    public function getSimilar(
        int $id,
        ?string $cursor = null,
        int $limit = 10,
    ): array {
        $target = HardwareComponent::query()
            ->with('type:id,code')
            ->select(['id', 'type_id', 'segment', 'release_year'])
            ->find($id);

        if (! $target) {
            throw (new ModelNotFoundException)->setModel(HardwareComponent::class, [$id]);
        }

        $query = HardwareComponent::query()
            ->select(self::LIST_COLUMNS)
            ->where('type_id', $target->type_id)
            ->where('id', '!=', $target->id);

        if ($target->segment !== null) {
            $hasSameSegment = HardwareComponent::query()
                ->where('type_id', $target->type_id)
                ->where('id', '!=', $target->id)
                ->where('segment', $target->segment)
                ->exists();

            if ($hasSameSegment) {
                $query->where('segment', $target->segment);
            }
        }

        $page = $this->paginator->paginate(
            query: $query,
            cursor: $cursor,
            limit: $limit,
            sortColumn: 'release_year',
            sortDirection: 'desc',
            idColumn: 'id',
        );

        $typeCode = $target->type?->code ?? '';

        return [
            'items' => $page['items']->map(fn (HardwareComponent $item): array => $this->formatListItem($item, $typeCode))->all(),
            'meta' => $page['meta'],
        ];
    }

    /**
     * Get cached filter facets for a component type.
     *
     * @return array<string, mixed>
     */
    public function getFacets(string $typeCode): array
    {
        $type = $this->resolveType($typeCode);

        return Cache::remember("hkb:explorer:facets:{$typeCode}", now()->addMinutes(10), function () use ($type): array {
            $typeId = $type['id'];
            $code = $type['code'];

            $manufacturers = DB::table('hardware_components')
                ->join('manufacturers', 'manufacturers.id', '=', 'hardware_components.manufacturer_id')
                ->where('hardware_components.type_id', $typeId)
                ->whereNull('hardware_components.deleted_at')
                ->groupBy('manufacturers.id', 'manufacturers.name', 'manufacturers.slug')
                ->orderBy('manufacturers.name')
                ->get([
                    'manufacturers.id',
                    'manufacturers.name',
                    'manufacturers.slug',
                    DB::raw('COUNT(*) as count'),
                ])
                ->map(fn ($row): array => [
                    'id' => (int) $row->id,
                    'name' => $row->name,
                    'slug' => $row->slug,
                    'count' => (int) $row->count,
                ])
                ->all();

            $years = DB::table('hardware_components')
                ->where('type_id', $typeId)
                ->whereNull('deleted_at')
                ->whereNotNull('release_year')
                ->distinct()
                ->orderByDesc('release_year')
                ->pluck('release_year')
                ->map(fn ($year): int => (int) $year)
                ->values()
                ->all();

            $segments = DB::table('hardware_components')
                ->where('type_id', $typeId)
                ->whereNull('deleted_at')
                ->whereNotNull('segment')
                ->groupBy('segment')
                ->orderBy('segment')
                ->get([
                    'segment',
                    DB::raw('COUNT(*) as count'),
                ])
                ->map(fn ($row): array => [
                    'value' => $row->segment,
                    'count' => (int) $row->count,
                ])
                ->all();

            $specFacets = [];
            $specClass = HardwareComponent::TYPE_SPEC_CLASSES[$code] ?? null;
            $facetColumns = self::FACET_SPEC_COLUMNS[$code] ?? [];

            if ($specClass !== null && $facetColumns !== []) {
                $specTable = (new $specClass)->getTable();
                foreach ($facetColumns as $column) {
                    $specFacets[$column] = DB::table($specTable)
                        ->whereNotNull($column)
                        ->distinct()
                        ->orderBy($column)
                        ->pluck($column)
                        ->values()
                        ->all();
                }
            }

            return [
                'type' => $type,
                'manufacturers' => $manufacturers,
                'years' => $years,
                'segments' => $segments,
                'spec_facets' => $specFacets,
            ];
        });
    }

    /**
     * Format a HardwareComponent model into a list summary item.
     *
     * @return array<string, mixed>
     */
    public function formatListItem(HardwareComponent $component, ?string $typeCode = null): array
    {
        $summary = is_array($component->list_summary_json) ? $component->list_summary_json : [];

        return [
            'id' => (int) $component->id,
            'type_id' => (int) $component->type_id,
            'type_code' => $typeCode ?? $this->resolveTypeCodeById((int) $component->type_id),
            'manufacturer_id' => (int) $component->manufacturer_id,
            'family' => $component->family,
            'model' => $component->model,
            'display_name' => $component->display_name,
            'slug' => $component->slug,
            'segment' => $component->segment,
            'release_year' => $component->release_year !== null ? (int) $component->release_year : null,
            'msrp_usd_cents' => $component->msrp_usd_cents !== null ? (int) $component->msrp_usd_cents : null,
            'image_path' => $component->image_path,
            'completeness_score' => (int) $component->completeness_score,
            'data_status' => $component->data_status,
            'specs' => $summary['specs'] ?? [],
            'headline_score' => $summary['headline_score'] ?? null,
            'list_summary' => [
                'specs' => $summary['specs'] ?? [],
                'headline_score' => $summary['headline_score'] ?? null,
            ],
        ];
    }

    /**
     * @return array{id: int, code: string, name_en: string, name_ar: string}
     */
    private function resolveType(string $typeCode): array
    {
        $types = Cache::remember('hkb:explorer:types_by_code', now()->addMinutes(15), function (): array {
            return ComponentType::query()
                ->get(['id', 'code', 'name_en', 'name_ar'])
                ->keyBy('code')
                ->map(fn (ComponentType $type): array => [
                    'id' => (int) $type->id,
                    'code' => $type->code,
                    'name_en' => $type->name_en,
                    'name_ar' => $type->name_ar,
                ])
                ->all();
        });

        if (! isset($types[$typeCode])) {
            throw (new ModelNotFoundException)->setModel(ComponentType::class, [$typeCode]);
        }

        return $types[$typeCode];
    }

    private function resolveTypeCodeById(int $typeId): ?string
    {
        $byId = Cache::remember('hkb:explorer:type_codes_by_id', now()->addMinutes(15), function (): array {
            return ComponentType::query()
                ->pluck('code', 'id')
                ->all();
        });

        return $byId[$typeId] ?? null;
    }

    /**
     * @param  array<string, mixed>  $filters
     */
    private function applyBaseFilters(Builder $query, array $filters, string $tablePrefix): void
    {
        if (! empty($filters['manufacturer_id'])) {
            $query->where("{$tablePrefix}.manufacturer_id", (int) $filters['manufacturer_id']);
        }

        if (! empty($filters['release_year'])) {
            $query->where("{$tablePrefix}.release_year", (int) $filters['release_year']);
        }

        if (! empty($filters['year_min'])) {
            $query->where("{$tablePrefix}.release_year", '>=', (int) $filters['year_min']);
        }

        if (! empty($filters['year_max'])) {
            $query->where("{$tablePrefix}.release_year", '<=', (int) $filters['year_max']);
        }

        if (! empty($filters['segment'])) {
            $query->where('hardware_components.segment', (string) $filters['segment']);
        }

        if (! empty($filters['data_status'])) {
            $query->where('hardware_components.data_status', (string) $filters['data_status']);
        }
    }

    /**
     * @param  array<string, mixed>  $filters
     * @param  array<string, mixed>  $specFilters
     */
    private function applyTypedSpecFilters(
        Builder $query,
        string $typeCode,
        array $filters,
        array $specFilters,
    ): void {
        $specClass = HardwareComponent::TYPE_SPEC_CLASSES[$typeCode];
        $specTable = (new $specClass)->getTable();

        $query->join($specTable, "{$specTable}.component_id", '=', 'hardware_components.id');

        // Use denormalized manufacturer_id and release_year on the typed spec table
        $this->applyBaseFilters($query, $filters, $specTable);

        foreach ($specFilters as $key => $value) {
            if (str_ends_with($key, '_min')) {
                $column = substr($key, 0, -4);
                $query->where("{$specTable}.{$column}", '>=', $value);
            } elseif (str_ends_with($key, '_max')) {
                $column = substr($key, 0, -4);
                $query->where("{$specTable}.{$column}", '<=', $value);
            } else {
                $query->where("{$specTable}.{$key}", '=', $value);
            }
        }
    }

    /**
     * @param  array<string, mixed>  $filters
     * @return array<string, mixed>
     */
    private function extractActiveSpecFilters(string $typeCode, array $filters): array
    {
        $rawSpecs = $filters['specs'] ?? null;
        if (! is_array($rawSpecs) || $rawSpecs === []) {
            return [];
        }

        $specClass = HardwareComponent::TYPE_SPEC_CLASSES[$typeCode] ?? null;
        if ($specClass === null) {
            return [];
        }

        $allowedColumns = array_values(array_diff(
            (new $specClass)->getFillable(),
            ['component_id', 'manufacturer_id', 'release_year']
        ));

        $validated = [];
        foreach ($rawSpecs as $key => $value) {
            if ($value === null || $value === '') {
                continue;
            }

            $key = (string) $key;
            $baseColumn = match (true) {
                str_ends_with($key, '_min') => substr($key, 0, -4),
                str_ends_with($key, '_max') => substr($key, 0, -4),
                default => $key,
            };

            if (in_array($baseColumn, $allowedColumns, true)) {
                $validated[$key] = $value;
            }
        }

        return $validated;
    }

    /**
     * @return array{0: string, 1: string}
     */
    private function resolveSort(string $sort): array
    {
        return match ($sort) {
            'oldest' => ['hardware_components.release_year', 'asc'],
            'name_asc' => ['hardware_components.display_name', 'asc'],
            'name_desc' => ['hardware_components.display_name', 'desc'],
            'completeness' => ['hardware_components.completeness_score', 'desc'],
            'msrp_asc' => ['hardware_components.msrp_usd_cents', 'asc'],
            'msrp_desc' => ['hardware_components.msrp_usd_cents', 'desc'],
            default => ['hardware_components.release_year', 'desc'],
        };
    }

    /**
     * @param  array<string, mixed>|null  $specsJson
     * @return array<string, mixed>
     */
    private function extractFullSpecs(?Model $typedSpec, ?array $specsJson): array
    {
        $specs = is_array($specsJson) ? $specsJson : [];

        if ($typedSpec !== null) {
            $raw = $typedSpec->toArray();
            unset($raw['component_id'], $raw['manufacturer_id'], $raw['release_year'], $raw['created_at'], $raw['updated_at']);
            $specs = array_merge($specs, $raw);
        }

        return $specs;
    }

    /**
     * @return array<string, mixed>|null
     */
    private function formatRelatedLink(?HardwareComponent $component): ?array
    {
        if (! $component) {
            return null;
        }

        return [
            'id' => (int) $component->id,
            'type_code' => $component->type?->code,
            'display_name' => $component->display_name,
            'slug' => $component->slug,
            'release_year' => $component->release_year !== null ? (int) $component->release_year : null,
            'image_path' => $component->image_path,
            'list_summary' => $component->list_summary_json ?? ['specs' => [], 'headline_score' => null],
        ];
    }
}

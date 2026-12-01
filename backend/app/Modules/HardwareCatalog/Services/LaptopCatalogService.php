<?php

namespace App\Modules\HardwareCatalog\Services;

use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\LaptopConfiguration;
use App\Modules\HardwareCatalog\Models\LaptopModel;
use App\Modules\HardwareCatalog\Models\StoreProductHardwareLink;
use App\Modules\Scoring\Services\ComponentScoringService;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Support\Facades\Cache;

class LaptopCatalogService
{
    public function __construct(
        private readonly SignedCursorPaginator $paginator,
        private readonly ComponentScoringService $scoringService,
    ) {}

    /**
     * List laptops with cursor pagination and filters.
     *
     * @param  array<string, mixed>  $filters
     * @return array{
     *     items: array<int, array<string, mixed>>,
     *     meta: array{next_cursor: string|null, prev_cursor: string|null, has_more: bool, limit: int}
     * }
     */
    public function list(
        array $filters = [],
        ?string $cursor = null,
        int $limit = SignedCursorPaginator::DEFAULT_LIMIT,
        string $sort = 'newest',
    ): array {
        $laptopTypeId = $this->resolveLaptopTypeId();
        $normalizedLimit = max(1, min($limit, SignedCursorPaginator::MAX_LIMIT));

        if ($laptopTypeId === null) {
            return [
                'items' => [],
                'meta' => [
                    'next_cursor' => null,
                    'prev_cursor' => null,
                    'has_more' => false,
                    'limit' => $normalizedLimit,
                ],
            ];
        }

        $query = HardwareComponent::query()
            ->select([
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
            ])
            ->join('laptop_models', 'laptop_models.component_id', '=', 'hardware_components.id')
            ->where('hardware_components.type_id', $laptopTypeId);

        $this->applyFilters($query, $filters);

        [$sortColumn, $sortDirection] = $this->resolveSort($sort);

        $page = $this->paginator->paginate(
            query: $query,
            cursor: $cursor,
            limit: $normalizedLimit,
            sortColumn: $sortColumn,
            sortDirection: $sortDirection,
            idColumn: 'hardware_components.id',
        );

        $page['items']->loadMissing([
            'manufacturer:id,name,slug,logo_path',
            'laptopModel',
            'laptopModel.configurations' => fn ($q) => $q->with([
                'cpu:id,display_name,slug',
                'gpu:id,display_name,slug',
            ])->orderBy('ram_gb')->orderBy('storage_gb'),
            'storeLinks' => fn ($q) => $q
                ->with([
                    'storeProduct' => fn ($pq) => $pq
                        ->where('is_active', true)
                        ->with(['inventory', 'primaryImage']),
                ])
                ->orderByDesc('is_primary')
                ->orderBy('id'),
        ]);

        $items = $page['items']
            ->map(fn (HardwareComponent $component): array => $this->formatListItem($component))
            ->values()
            ->all();

        return [
            'items' => $items,
            'meta' => $page['meta'],
        ];
    }

    /**
     * Get full laptop detail by slug, including configurations, mobile scores, and store links.
     *
     * @return array<string, mixed>
     */
    public function getDetailBySlug(string $slug, string $locale = 'en'): array
    {
        $laptopTypeId = $this->resolveLaptopTypeId();
        $locale = $locale === 'ar' ? 'ar' : 'en';

        if ($laptopTypeId === null) {
            throw (new ModelNotFoundException)->setModel(HardwareComponent::class, [$slug]);
        }

        $component = HardwareComponent::query()
            ->with([
                'type:id,code,name_en,name_ar',
                'manufacturer:id,name,slug,website,logo_path',
                'source:id,name,type,url',
                'laptopModel',
                'laptopModel.configurations' => fn ($q) => $q->with([
                    'cpu' => fn ($cq) => $cq->with(['type:id,code', 'cpuSpec', 'scores']),
                    'gpu' => fn ($gq) => $gq->with(['type:id,code', 'gpuSpec', 'scores']),
                ])->orderBy('ram_gb')->orderBy('storage_gb'),
                'storeLinks' => fn ($q) => $q
                    ->with([
                        'storeProduct' => fn ($pq) => $pq
                            ->where('is_active', true)
                            ->with(['inventory', 'primaryImage']),
                    ])
                    ->orderByDesc('is_primary')
                    ->orderBy('id'),
            ])
            ->where('type_id', $laptopTypeId)
            ->where('slug', $slug)
            ->first();

        if (! $component || ! $component->laptopModel) {
            throw (new ModelNotFoundException)->setModel(HardwareComponent::class, [$slug]);
        }

        $laptopModel = $component->laptopModel;
        $configurations = $laptopModel->configurations->map(function (LaptopConfiguration $config) use ($laptopModel, $locale): array {
            $mobileScores = $this->computeMobileScores($laptopModel, $config, $locale);

            return [
                'id' => (int) $config->id,
                'sku' => $config->sku,
                'region' => $config->region,
                'cpu' => $config->cpu ? [
                    'id' => (int) $config->cpu->id,
                    'display_name' => $config->cpu->display_name,
                    'slug' => $config->cpu->slug,
                    'cores' => $config->cpu->cpuSpec?->cores,
                    'threads' => $config->cpu->cpuSpec?->threads,
                    'tdp_w' => $config->cpu->cpuSpec?->tdp_w,
                ] : null,
                'gpu' => $config->gpu ? [
                    'id' => (int) $config->gpu->id,
                    'display_name' => $config->gpu->display_name,
                    'slug' => $config->gpu->slug,
                    'vram_gb' => $config->gpu->gpuSpec?->vram_gb,
                    'is_integrated' => $config->gpu->gpuSpec?->is_integrated,
                ] : null,
                'ram_gb' => (int) $config->ram_gb,
                'ram_type' => $config->ram_type,
                'ram_speed_mts' => $config->ram_speed_mts,
                'ram_soldered' => $config->ram_soldered,
                'storage_gb' => (int) $config->storage_gb,
                'storage_kind' => $config->storage_kind,
                'gpu_tgp_w' => $config->gpu_tgp_w,
                'mobile_scores' => $mobileScores,
            ];
        })->values()->all();

        $primaryConfig = $laptopModel->configurations->first();
        $mobileScores = $this->computeMobileScores($laptopModel, $primaryConfig, $locale);
        $storeLinks = $this->formatStoreLinks($component);

        return [
            'id' => (int) $component->id,
            'slug' => $component->slug,
            'display_name' => $component->display_name,
            'family' => $component->family,
            'model' => $component->model,
            'segment' => $component->segment,
            'release_year' => $component->release_year !== null ? (int) $component->release_year : null,
            'msrp_usd_cents' => $component->msrp_usd_cents !== null ? (int) $component->msrp_usd_cents : null,
            'image_path' => $component->image_path,
            'data_status' => $component->data_status,
            'manufacturer' => $component->manufacturer ? [
                'id' => (int) $component->manufacturer->id,
                'name' => $component->manufacturer->name,
                'slug' => $component->manufacturer->slug,
                'website' => $component->manufacturer->website,
                'logo_path' => $component->manufacturer->logo_path,
            ] : null,
            'specs' => [
                'series' => $laptopModel->series,
                'category' => $laptopModel->category,
                'screen_size_in' => $laptopModel->screen_size_in,
                'resolution' => $laptopModel->resolution,
                'refresh_hz' => $laptopModel->refresh_hz,
                'panel_type' => $laptopModel->panel_type,
                'srgb_pct' => $laptopModel->srgb_pct,
                'weight_kg' => $laptopModel->weight_kg,
                'battery_wh' => $laptopModel->battery_wh,
                'charger_w' => $laptopModel->charger_w,
                'ports' => $laptopModel->ports_json ?? [],
                'upgradeable_ram' => $laptopModel->upgradeable_ram,
                'upgradeable_storage' => $laptopModel->upgradeable_storage,
                'cooling_tier' => $laptopModel->cooling_tier,
                'keyboard_layouts' => $laptopModel->keyboard_layouts,
            ],
            'mobile_scores' => $mobileScores,
            'laptop_extras' => $this->buildLaptopExtras($laptopModel, $primaryConfig, $locale),
            'laptop_configurations' => $configurations,
            'store_links' => $storeLinks,
            'primary_store_link' => $storeLinks[0] ?? null,
        ];
    }

    /**
     * Compute mobile scores for a laptop model and optional configuration.
     *
     * @return array<string, mixed>
     */
    public function computeMobileScores(
        LaptopModel $laptop,
        ?LaptopConfiguration $config = null,
        string $locale = 'en',
    ): array {
        $weightKg = $laptop->weight_kg ?? 1.8;
        $screenIn = $laptop->screen_size_in ?? 15.6;
        $portabilityScore = $this->clampScore(100.0 - max(0.0, ($weightKg - 0.9) * 32.0) - max(0.0, ($screenIn - 13.3) * 4.5));

        $batteryWh = $laptop->battery_wh ?? 60.0;
        $cpuTdp = (float) ($config?->cpu?->cpuSpec?->tdp_w ?? 28.0);
        $gpuTgp = (float) ($config?->gpu_tgp_w ?? ($config?->gpu?->gpuSpec?->tdp_w ?? 0.0));
        $refreshHz = (float) ($laptop->refresh_hz ?? 60);
        $powerDrawFactor = ($cpuTdp * 0.45) + ($gpuTgp * 0.22) + (($refreshHz > 120) ? 4.0 : 0.0);
        $batteryEstHours = round(max(2.0, min(18.0, ($batteryWh / max(6.5, $powerDrawFactor * 0.35 + 4.5)))), 1);
        $batteryScore = $this->clampScore(($batteryEstHours / 14.0) * 100.0);

        $srgb = (float) ($laptop->srgb_pct ?? 72);
        $panel = strtolower((string) ($laptop->panel_type ?? 'ips'));
        $panelBonus = match (true) {
            str_contains($panel, 'oled') || str_contains($panel, 'mini-led') => 15.0,
            str_contains($panel, 'ips') => 6.0,
            default => 0.0,
        };
        $refreshBonus = match (true) {
            $refreshHz >= 240 => 15.0,
            $refreshHz >= 144 => 12.0,
            $refreshHz >= 120 => 9.0,
            $refreshHz >= 90 => 5.0,
            default => 0.0,
        };
        $displayScore = $this->clampScore(($srgb * 0.72) + $panelBonus + $refreshBonus);

        $coolingTier = (int) ($laptop->cooling_tier ?? 3);
        $thermalBase = match ($coolingTier) {
            5 => 94.0,
            4 => 84.0,
            3 => 72.0,
            2 => 58.0,
            default => 45.0,
        };
        $thermalPenalty = $gpuTgp > 130 ? 6.0 : 0.0;
        $thermalScore = $this->clampScore($thermalBase - $thermalPenalty);

        $performanceScore = 50.0;
        if ($config) {
            $cpuScore = $this->resolveComponentHeadlineScore($config->cpu);
            $gpuScore = $config->gpu ? $this->resolveComponentHeadlineScore($config->gpu) : 25.0;
            $ramBonus = min(15.0, ((int) $config->ram_gb / 32.0) * 10.0);
            $performanceScore = $this->clampScore(($cpuScore * 0.45) + ($gpuScore * 0.45) + $ramBonus);
        }

        $overall = round(
            ($portabilityScore * 0.20)
            + ($batteryScore * 0.20)
            + ($displayScore * 0.20)
            + ($thermalScore * 0.15)
            + ($performanceScore * 0.25),
            2
        );

        return [
            'overall' => $overall,
            'portability' => round($portabilityScore, 2),
            'battery' => round($batteryScore, 2),
            'battery_est_hours' => $batteryEstHours,
            'display' => round($displayScore, 2),
            'thermals' => round($thermalScore, 2),
            'performance' => round($performanceScore, 2),
            'locale' => $locale,
        ];
    }

    /**
     * Build `laptop_extras` payload for BuildReportGeneratorService and laptop detail.
     *
     * @return array<string, mixed>
     */
    public function buildLaptopExtras(
        LaptopModel $laptop,
        ?LaptopConfiguration $config = null,
        string $locale = 'en',
    ): array {
        $scores = $this->computeMobileScores($laptop, $config, $locale);
        $hours = $scores['battery_est_hours'];
        $weight = $laptop->weight_kg;
        $coolingTier = (int) ($laptop->cooling_tier ?? 3);
        $isAr = $locale === 'ar';

        $portabilityLabel = match (true) {
            $weight !== null && $weight <= 1.35 => $isAr ? 'خفيف الوزن جداً وسهل التنقل' : 'Ultra-portable',
            $weight !== null && $weight <= 1.90 => $isAr ? 'مناسب للتنقل اليومي' : 'Balanced daily portability',
            default => $isAr ? 'ثقيل نسبياً وموجه للمكتب' : 'Desktop-replacement weight',
        };

        $thermalLabel = match (true) {
            $coolingTier >= 4 => $isAr ? 'تبريد متقدم مناسب للأحمال الطويلة' : 'Advanced cooling for sustained loads',
            $coolingTier === 3 => $isAr ? 'تبريد قياسي جيد للاستخدام المتوازن' : 'Standard cooling for balanced workloads',
            default => $isAr ? 'تبريد محدود تحت الضغط المستمر' : 'Compact cooling; may throttle under sustained load',
        };

        $displayNotes = sprintf(
            '%s" %s %s %sHz%s',
            $laptop->screen_size_in ?? 'N/A',
            $laptop->resolution ?? '',
            $laptop->panel_type ?? '',
            $laptop->refresh_hz ?? 60,
            $laptop->srgb_pct !== null ? " ({$laptop->srgb_pct}% sRGB)" : ''
        );

        return [
            'laptop_id' => (int) $laptop->component_id,
            'configuration_id' => $config ? (int) $config->id : null,
            'category' => $laptop->category,
            'battery_est' => [
                'hours' => $hours,
                'battery_wh' => $laptop->battery_wh,
                'score' => $scores['battery'],
                'summary' => $isAr
                    ? "عمر بطارية مقدر حوالي {$hours} ساعة للاستخدام المختلط"
                    : "Estimated ~{$hours} hours mixed-use battery life",
            ],
            'portability' => [
                'weight_kg' => $laptop->weight_kg,
                'screen_size_in' => $laptop->screen_size_in,
                'score' => $scores['portability'],
                'summary' => $portabilityLabel,
            ],
            'thermals' => [
                'cooling_tier' => $coolingTier,
                'gpu_tgp_w' => $config?->gpu_tgp_w,
                'score' => $scores['thermals'],
                'summary' => $thermalLabel,
            ],
            'display_notes' => [
                'screen_size_in' => $laptop->screen_size_in,
                'resolution' => $laptop->resolution,
                'refresh_hz' => $laptop->refresh_hz,
                'panel_type' => $laptop->panel_type,
                'srgb_pct' => $laptop->srgb_pct,
                'score' => $scores['display'],
                'summary' => trim(preg_replace('/\s+/', ' ', $displayNotes) ?? $displayNotes),
            ],
            'mobile_scores' => $scores,
        ];
    }

    /**
     * @param  Builder<HardwareComponent>  $query
     * @param  array<string, mixed>  $filters
     */
    private function applyFilters(Builder $query, array $filters): void
    {
        if (! empty($filters['category'])) {
            $query->where('laptop_models.category', (string) $filters['category']);
        }

        if (! empty($filters['ram_gb'])) {
            $ramGb = (int) $filters['ram_gb'];
            $query->whereExists(function ($sub) use ($ramGb): void {
                $sub->selectRaw('1')
                    ->from('laptop_configurations')
                    ->whereColumn('laptop_configurations.laptop_id', 'laptop_models.component_id')
                    ->where('laptop_configurations.ram_gb', '=', $ramGb);
            });
        }

        if (! empty($filters['min_refresh_hz'])) {
            $query->where('laptop_models.refresh_hz', '>=', (int) $filters['min_refresh_hz']);
        }

        if (! empty($filters['max_weight_kg'])) {
            $query->where('laptop_models.weight_kg', '<=', (float) $filters['max_weight_kg']);
        }

        if (! empty($filters['manufacturer_id'])) {
            $query->where('hardware_components.manufacturer_id', (int) $filters['manufacturer_id']);
        }

        if (! empty($filters['search'])) {
            $term = trim((string) $filters['search']);
            if ($term !== '') {
                $like = '%'.str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], $term).'%';
                $query->where(function (Builder $q) use ($like): void {
                    $q->where('hardware_components.display_name', 'LIKE', $like)
                        ->orWhere('hardware_components.family', 'LIKE', $like)
                        ->orWhere('hardware_components.model', 'LIKE', $like)
                        ->orWhere('laptop_models.series', 'LIKE', $like)
                        ->orWhereHas('manufacturer', fn (Builder $mq) => $mq->where('name', 'LIKE', $like));
                });
            }
        }
    }

    /**
     * @return array{0: string, 1: string}
     */
    private function resolveSort(string $sort): array
    {
        return match ($sort) {
            'price_asc' => ['hardware_components.msrp_usd_cents', 'asc'],
            'price_desc' => ['hardware_components.msrp_usd_cents', 'desc'],
            'weight_asc' => ['laptop_models.weight_kg', 'asc'],
            'refresh_desc' => ['laptop_models.refresh_hz', 'desc'],
            'oldest' => ['hardware_components.release_year', 'asc'],
            default => ['hardware_components.release_year', 'desc'],
        };
    }

    /**
     * @return array<string, mixed>
     */
    private function formatListItem(HardwareComponent $component): array
    {
        $laptop = $component->laptopModel;
        $configs = $laptop?->configurations ?? collect();
        $storeLinks = $this->formatStoreLinks($component);

        return [
            'id' => (int) $component->id,
            'slug' => $component->slug,
            'display_name' => $component->display_name,
            'manufacturer' => $component->manufacturer ? [
                'id' => (int) $component->manufacturer->id,
                'name' => $component->manufacturer->name,
                'slug' => $component->manufacturer->slug,
                'logo_path' => $component->manufacturer->logo_path,
            ] : null,
            'release_year' => $component->release_year !== null ? (int) $component->release_year : null,
            'msrp_usd_cents' => $component->msrp_usd_cents !== null ? (int) $component->msrp_usd_cents : null,
            'image_path' => $component->image_path,
            'category' => $laptop?->category,
            'series' => $laptop?->series,
            'screen_size_in' => $laptop?->screen_size_in,
            'resolution' => $laptop?->resolution,
            'refresh_hz' => $laptop?->refresh_hz,
            'panel_type' => $laptop?->panel_type,
            'weight_kg' => $laptop?->weight_kg,
            'battery_wh' => $laptop?->battery_wh,
            'configurations_count' => $configs->count(),
            'ram_options_gb' => $configs->pluck('ram_gb')->unique()->sort()->values()->all(),
            'storage_options_gb' => $configs->pluck('storage_gb')->unique()->sort()->values()->all(),
            'has_store_link' => $storeLinks !== [],
            'primary_store_link' => $storeLinks[0] ?? null,
        ];
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    private function formatStoreLinks(HardwareComponent $component): array
    {
        return $component->storeLinks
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
    }

    private function resolveComponentHeadlineScore(?HardwareComponent $component): float
    {
        if (! $component) {
            return 0.0;
        }

        $version = (int) config('hkb.scoring_version', 1);
        $scores = $component->scores->where('scoring_version', $version);
        if ($scores->isNotEmpty()) {
            return round((float) $scores->avg('normalized_score'), 2);
        }

        $preview = $this->scoringService->previewComponent($component);
        if (! empty($preview['metrics'])) {
            $vals = array_map(fn (array $m): float => (float) $m['normalized_score'], $preview['metrics']);

            return round(array_sum($vals) / count($vals), 2);
        }

        return (float) ($component->list_summary_json['headline_score'] ?? 50.0);
    }

    private function clampScore(float $score): float
    {
        return round(max(0.0, min(100.0, $score)), 2);
    }

    private function resolveLaptopTypeId(): ?int
    {
        return Cache::remember('hkb:laptop_type_id', now()->addMinutes(15), function (): ?int {
            $id = ComponentType::query()->where('code', 'laptop')->value('id');

            return $id !== null ? (int) $id : null;
        });
    }
}

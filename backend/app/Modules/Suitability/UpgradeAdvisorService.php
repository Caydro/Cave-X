<?php

namespace App\Modules\Suitability;

use App\Modules\Compatibility\Scopes\CompatibilityQueryFilter;
use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use Illuminate\Support\Collection;

class UpgradeAdvisorService
{
    private const UPGRADABLE_TYPES = ['gpu', 'cpu', 'ram', 'storage'];

    public function __construct(
        private readonly WorkloadEvaluatorService $workloadEvaluator,
        private readonly CompatibilityQueryFilter $compatibilityFilter,
    ) {}

    /**
     * Recommend compatible single-part upgrades ranked by score gain,
     * prioritizing components linked to store products.
     *
     * @param  array<int, int>  $componentIds
     * @return array{
     *     workload_code: string|null,
     *     baseline_score: float,
     *     budget_usd_cents: int|null,
     *     recommendations: array<int, array<string, mixed>>
     * }
     */
    public function recommend(
        array $componentIds,
        ?string $workloadCode = null,
        ?int $budgetUsdCents = null,
        string $locale = 'en',
        int $limit = 5,
        ?int $scoringVersion = null
    ): array {
        $locale = $locale === 'ar' ? 'ar' : 'en';
        $components = $this->workloadEvaluator->resolveComponents($componentIds);
        $baselineScore = $this->computeTargetScore($components, $workloadCode, $locale, $scoringVersion);

        $typeIds = ComponentType::query()
            ->whereIn('code', self::UPGRADABLE_TYPES)
            ->pluck('id', 'code');

        $recommendations = [];

        foreach (self::UPGRADABLE_TYPES as $typeCode) {
            $typeId = $typeIds->get($typeCode);
            if (! $typeId) {
                continue;
            }

            $currentComponent = $components->first(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === $typeCode);
            $otherComponents = $components->reject(
                fn (HardwareComponent $c): bool => $currentComponent !== null && $c->id === $currentComponent->id
            )->values();
            $otherIds = $otherComponents->pluck('id')->all();

            $query = HardwareComponent::query()
                ->with([
                    'type:id,code',
                    'manufacturer:id,name,slug',
                    'cpuSpec',
                    'gpuSpec',
                    'ramSpec',
                    'storageSpec',
                    'scores',
                    'storeLinks.storeProduct:id,name_en,name_ar,slug,base_price_piastres,sale_price_piastres',
                ])
                ->withCount('storeLinks')
                ->where('hardware_components.type_id', $typeId);

            if ($currentComponent !== null) {
                $query->where('hardware_components.id', '!=', $currentComponent->id);
            }

            if ($otherIds !== []) {
                $this->compatibilityFilter->apply($query, $typeCode, $otherIds);
            }

            if ($budgetUsdCents !== null) {
                $query->where(function ($q) use ($budgetUsdCents): void {
                    $q->where('hardware_components.msrp_usd_cents', '<=', $budgetUsdCents)
                        ->orWhere(function ($q2): void {
                            $q2->whereNull('hardware_components.msrp_usd_cents')
                                ->whereHas('storeLinks');
                        });
                });
            }

            $candidates = $query
                ->orderByDesc('store_links_count')
                ->orderByDesc('hardware_components.completeness_score')
                ->limit(10)
                ->get();

            foreach ($candidates as $candidate) {
                $candidateBuild = $otherComponents->concat([$candidate]);
                $newScore = $this->computeTargetScore($candidateBuild, $workloadCode, $locale, $scoringVersion);
                $gain = round($newScore - $baselineScore, 2);

                if ($gain <= 0.0) {
                    continue;
                }

                $hasStoreLink = (int) $candidate->store_links_count > 0;
                $storeLinks = $candidate->storeLinks->map(fn ($link): array => [
                    'store_product_id' => $link->store_product_id,
                    'is_primary' => (bool) $link->is_primary,
                    'product' => $link->storeProduct ? [
                        'id' => $link->storeProduct->id,
                        'name' => $locale === 'ar' ? ($link->storeProduct->name_ar ?: $link->storeProduct->name_en) : $link->storeProduct->name_en,
                        'name_en' => $link->storeProduct->name_en,
                        'name_ar' => $link->storeProduct->name_ar,
                        'slug' => $link->storeProduct->slug,
                        'base_price_piastres' => $link->storeProduct->base_price_piastres,
                        'sale_price_piastres' => $link->storeProduct->sale_price_piastres,
                    ] : null,
                ])->values()->all();

                $reasonEn = $currentComponent
                    ? sprintf('Upgrading %s to %s improves score by +%.1f points.', $currentComponent->display_name, $candidate->display_name, $gain)
                    : sprintf('Adding %s improves score by +%.1f points.', $candidate->display_name, $gain);

                $reasonAr = $currentComponent
                    ? sprintf('الترقية من %s إلى %s ترفع التقييم بمقدار +%.1f نقطة.', $currentComponent->display_name, $candidate->display_name, $gain)
                    : sprintf('إضافة %s ترفع التقييم بمقدار +%.1f نقطة.', $candidate->display_name, $gain);

                $recommendations[] = [
                    'slot' => $typeCode,
                    'current_component' => $currentComponent ? [
                        'id' => $currentComponent->id,
                        'display_name' => $currentComponent->display_name,
                        'slug' => $currentComponent->slug,
                        'msrp_usd_cents' => $currentComponent->msrp_usd_cents,
                    ] : null,
                    'recommended_component' => [
                        'id' => $candidate->id,
                        'display_name' => $candidate->display_name,
                        'slug' => $candidate->slug,
                        'msrp_usd_cents' => $candidate->msrp_usd_cents,
                        'manufacturer' => $candidate->manufacturer?->name,
                    ],
                    'score_before' => $baselineScore,
                    'score_after' => $newScore,
                    'score_gain' => $gain,
                    'has_store_link' => $hasStoreLink,
                    'store_links' => $storeLinks,
                    'reason_en' => $reasonEn,
                    'reason_ar' => $reasonAr,
                    'reason' => $locale === 'ar' ? $reasonAr : $reasonEn,
                ];
            }
        }

        usort($recommendations, function (array $a, array $b): int {
            if ($a['has_store_link'] !== $b['has_store_link']) {
                return $b['has_store_link'] <=> $a['has_store_link'];
            }

            if ($a['score_gain'] !== $b['score_gain']) {
                return $b['score_gain'] <=> $a['score_gain'];
            }

            $priceA = $a['recommended_component']['msrp_usd_cents'] ?? PHP_INT_MAX;
            $priceB = $b['recommended_component']['msrp_usd_cents'] ?? PHP_INT_MAX;

            return $priceA <=> $priceB;
        });

        return [
            'workload_code' => $workloadCode,
            'baseline_score' => $baselineScore,
            'budget_usd_cents' => $budgetUsdCents,
            'recommendations' => array_slice($recommendations, 0, max(1, $limit)),
        ];
    }

    /**
     * @param  Collection<int, HardwareComponent>  $components
     */
    private function computeTargetScore(
        Collection $components,
        ?string $workloadCode,
        string $locale,
        ?int $scoringVersion
    ): float {
        if ($workloadCode !== null) {
            $eval = $this->workloadEvaluator->evaluateOne($components, $workloadCode, $locale, $scoringVersion);

            return (float) ($eval['score'] ?? 0.0);
        }

        $evals = $this->workloadEvaluator->evaluateAll($components, null, $locale, $scoringVersion);
        $coreEvals = array_values(array_filter($evals, fn (array $e): bool => $e['is_core_mvp'] === true));
        $target = $coreEvals !== [] ? $coreEvals : $evals;

        if ($target === []) {
            return 0.0;
        }

        $sum = array_sum(array_map(fn (array $e): float => (float) $e['score'], $target));

        return round($sum / count($target), 2);
    }
}

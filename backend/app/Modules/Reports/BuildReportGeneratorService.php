<?php

namespace App\Modules\Reports;

use App\Modules\Compatibility\CompatibilityCheckerService;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\LaptopConfiguration;
use App\Modules\HardwareCatalog\Services\LaptopCatalogService;
use App\Modules\Reports\Models\BuildReport;
use App\Modules\Suitability\BottleneckAnalyzerService;
use App\Modules\Suitability\SoftwareCompatibilityService;
use App\Modules\Suitability\UpgradeAdvisorService;
use App\Modules\Suitability\WorkloadEvaluatorService;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Cache;

class BuildReportGeneratorService
{
    public function __construct(
        private readonly CompatibilityCheckerService $compatibilityChecker,
        private readonly WorkloadEvaluatorService $workloadEvaluator,
        private readonly BottleneckAnalyzerService $bottleneckAnalyzer,
        private readonly UpgradeAdvisorService $upgradeAdvisor,
        private readonly LaptopCatalogService $laptopCatalog,
        private readonly SoftwareCompatibilityService $softwareCompatibility,
    ) {}

    /**
     * Generate (or retrieve cached) Section 9.1 Hardware Suitability Report JSON.
     *
     * @param  array<int, int>  $componentIds
     * @return array<string, mixed>
     */
    public function generate(
        array $componentIds,
        string $locale = 'en',
        ?int $buildId = null,
        ?string $targetWorkloadCode = null,
        bool $forceRefresh = false,
        ?int $laptopConfigurationId = null,
    ): array {
        $ids = $this->normalizeIds($componentIds);
        $locale = $locale === 'ar' ? 'ar' : 'en';
        $scoringVersion = (int) config('hkb.scoring_version', 1);
        $rulesetVersion = (int) config('hkb.ruleset_version', 1);

        $laptopConfig = null;
        if ($laptopConfigurationId !== null) {
            $laptopConfig = LaptopConfiguration::query()
                ->with([
                    'laptop.component.manufacturer:id,name,slug',
                    'laptop.component.storeLinks',
                    'cpu' => fn ($q) => $q->with(['type:id,code', 'cpuSpec', 'scores']),
                    'gpu' => fn ($q) => $q->with(['type:id,code', 'gpuSpec', 'scores']),
                ])
                ->find($laptopConfigurationId);

            if (! $laptopConfig || ! $laptopConfig->laptop) {
                throw (new ModelNotFoundException)->setModel(LaptopConfiguration::class, [$laptopConfigurationId]);
            }

            if ($ids === []) {
                $ids = $this->normalizeIds(array_filter([
                    $laptopConfig->cpu_id,
                    $laptopConfig->gpu_id,
                ]));
            }
        }

        $buildHash = $this->computeBuildHash($ids, $laptopConfigurationId);
        $cacheKey = $this->cacheKey($buildHash, $scoringVersion, $rulesetVersion, $locale);

        if (! $forceRefresh) {
            $cached = Cache::get($cacheKey);
            if (is_array($cached)) {
                $cached['meta']['cached'] = true;

                return $cached;
            }

            $existing = BuildReport::query()
                ->where('build_hash', $buildHash)
                ->where('scoring_version', $scoringVersion)
                ->where('ruleset_version', $rulesetVersion)
                ->where('locale', $locale)
                ->first();

            if ($existing && is_array($existing->report_json)) {
                $report = $existing->report_json;
                $report['meta']['cached'] = true;
                Cache::put($cacheKey, $report, now()->addHours(6));

                return $report;
            }
        }

        $components = $this->workloadEvaluator->resolveComponents($ids);
        $components->loadMissing(['manufacturer:id,name,slug', 'storeLinks']);

        $compatibility = $this->compatibilityChecker->check($ids);
        $workloads = $this->workloadEvaluator->evaluateAll($components, null, $locale, $scoringVersion);
        $bottlenecks = $this->bottleneckAnalyzer->analyze($components, $locale, $scoringVersion, $compatibility);
        $upgrades = $this->upgradeAdvisor->recommend($ids, $targetWorkloadCode, null, $locale, 5, $scoringVersion);

        $power = $this->buildPowerSummary($components, $compatibility);
        $summary = $this->buildSummary($components, $compatibility, $workloads, $bottlenecks, $targetWorkloadCode);
        if ($laptopConfig && $laptopConfig->laptop?->component?->msrp_usd_cents !== null && $summary['total_msrp_usd_cents'] === 0) {
            $summary['total_msrp_usd_cents'] = (int) $laptopConfig->laptop->component->msrp_usd_cents;
        }

        $formattedComponents = $this->formatComponents($components);
        $laptopExtras = $laptopConfig && $laptopConfig->laptop
            ? $this->laptopCatalog->buildLaptopExtras($laptopConfig->laptop, $laptopConfig, $locale)
            : null;

        $softwareEval = $this->softwareCompatibility->evaluate(
            componentIds: $ids,
            laptopConfigurationId: $laptopConfigurationId,
            locale: $locale,
        );
        $softwareChecks = [
            'summary' => $softwareEval['summary'],
            'items' => $softwareEval['results'],
        ];

        $generatedAt = now()->toIso8601String();

        $report = [
            'meta' => [
                'build_id' => $buildId,
                'laptop_configuration_id' => $laptopConfigurationId,
                'build_hash' => $buildHash,
                'scoring_version' => $scoringVersion,
                'ruleset_version' => $rulesetVersion,
                'locale' => $locale,
                'generated_at' => $generatedAt,
                'cached' => false,
            ],
            'summary' => $summary,
            'components' => $formattedComponents,
            'laptop_extras' => $laptopExtras,
            'compatibility' => $compatibility,
            'power' => $power,
            'workloads' => $workloads,
            'bottlenecks' => $bottlenecks,
            'upgrades' => $upgrades['recommendations'] ?? [],
            'software_checks' => $softwareChecks,
            'disclaimers' => $this->disclaimers($locale),
        ];

        BuildReport::query()->updateOrCreate(
            [
                'build_hash' => $buildHash,
                'scoring_version' => $scoringVersion,
                'ruleset_version' => $rulesetVersion,
                'locale' => $locale,
            ],
            [
                'build_id' => $buildId,
                'report_json' => $report,
                'generated_at' => now(),
            ]
        );

        Cache::put($cacheKey, $report, now()->addHours(6));

        return $report;
    }

    /**
     * Compare two builds and return both reports alongside score, wattage, price, and workload deltas.
     *
     * @param  array<int, int>  $buildAIds
     * @param  array<int, int>  $buildBIds
     * @return array<string, mixed>
     */
    public function compare(
        array $buildAIds,
        array $buildBIds,
        string $locale = 'en',
        ?string $workloadCode = null
    ): array {
        $reportA = $this->generate($buildAIds, $locale, null, $workloadCode);
        $reportB = $this->generate($buildBIds, $locale, null, $workloadCode);

        $scoreA = (float) ($reportA['summary']['overall_score'] ?? 0);
        $scoreB = (float) ($reportB['summary']['overall_score'] ?? 0);
        $scoreDelta = round($scoreB - $scoreA, 2);

        $wattA = (int) ($reportA['power']['estimated_wattage'] ?? 0);
        $wattB = (int) ($reportB['power']['estimated_wattage'] ?? 0);

        $priceA = (int) ($reportA['summary']['total_msrp_usd_cents'] ?? 0);
        $priceB = (int) ($reportB['summary']['total_msrp_usd_cents'] ?? 0);

        $workloadsA = collect($reportA['workloads'] ?? [])->keyBy('workload_code');
        $workloadsB = collect($reportB['workloads'] ?? [])->keyBy('workload_code');

        $workloadDeltas = [];
        foreach ($workloadsA as $code => $wA) {
            $wB = $workloadsB->get($code);
            if (! $wB) {
                continue;
            }
            $sA = (float) $wA['score'];
            $sB = (float) $wB['score'];
            $workloadDeltas[] = [
                'workload_code' => $code,
                'name' => $wA['name'] ?? $code,
                'score_a' => $sA,
                'score_b' => $sB,
                'delta' => round($sB - $sA, 2),
                'verdict_a' => $wA['verdict'],
                'verdict_b' => $wB['verdict'],
            ];
        }

        $winner = match (true) {
            $scoreDelta > 0.5 => 'build_b',
            $scoreDelta < -0.5 => 'build_a',
            default => 'tie',
        };

        return [
            'build_a' => $reportA,
            'build_b' => $reportB,
            'deltas' => [
                'overall_score_delta' => $scoreDelta,
                'estimated_wattage_delta' => $wattB - $wattA,
                'total_msrp_usd_cents_delta' => $priceB - $priceA,
                'winner' => $winner,
                'workloads' => $workloadDeltas,
            ],
        ];
    }

    /**
     * @param  array<int, int>  $componentIds
     * @return array<int, int>
     */
    private function normalizeIds(array $componentIds): array
    {
        $ids = array_values(array_unique(array_filter(array_map('intval', $componentIds), fn (int $id): bool => $id > 0)));
        sort($ids);

        return $ids;
    }

    /**
     * @param  array<int, int>  $sortedIds
     */
    public function computeBuildHash(array $sortedIds, ?int $laptopConfigurationId = null): string
    {
        $raw = implode(',', $sortedIds);
        if ($laptopConfigurationId !== null) {
            $raw .= ':laptop:'.$laptopConfigurationId;
        }

        return hash('sha256', $raw);
    }

    private function cacheKey(string $buildHash, int $scoringVersion, int $rulesetVersion, string $locale): string
    {
        return "hkb:report:{$buildHash}:v{$scoringVersion}:r{$rulesetVersion}:{$locale}";
    }

    /**
     * @param  Collection<int, HardwareComponent>  $components
     * @param  array<string, mixed>  $compatibility
     * @return array<string, mixed>
     */
    private function buildPowerSummary($components, array $compatibility): array
    {
        $psu = $components->first(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'psu');
        $estimated = (int) ($compatibility['estimated_wattage'] ?? 0);
        $recommended = (int) ($compatibility['recommended_psu_wattage'] ?? 0);
        $psuWattage = $psu?->psuSpec?->wattage;

        $headroomWatts = null;
        $headroomPct = null;
        $status = 'unknown';

        if ($psuWattage !== null && $estimated > 0) {
            $headroomWatts = $psuWattage - $estimated;
            $headroomPct = $psuWattage > 0 ? round(($headroomWatts / $psuWattage) * 100, 1) : 0.0;
            $status = match (true) {
                $headroomWatts < 0 => 'insufficient',
                $headroomPct < 15.0 => 'tight',
                default => 'ok',
            };
        }

        return [
            'estimated_wattage' => $estimated,
            'recommended_psu_wattage' => $recommended,
            'psu_wattage' => $psuWattage,
            'headroom_watts' => $headroomWatts,
            'headroom_pct' => $headroomPct,
            'status' => $status,
        ];
    }

    /**
     * @param  Collection<int, HardwareComponent>  $components
     * @param  array<string, mixed>  $compatibility
     * @param  array<int, array<string, mixed>>  $workloads
     * @param  array<int, array<string, mixed>>  $bottlenecks
     * @return array<string, mixed>
     */
    private function buildSummary($components, array $compatibility, array $workloads, array $bottlenecks, ?string $targetWorkloadCode): array
    {
        $coreWorkloads = array_values(array_filter($workloads, fn (array $w): bool => ($w['is_core_mvp'] ?? false) === true));
        $pool = $coreWorkloads !== [] ? $coreWorkloads : $workloads;

        $overallScore = 0.0;
        if ($targetWorkloadCode !== null) {
            $found = collect($workloads)->firstWhere('workload_code', $targetWorkloadCode);
            $overallScore = (float) ($found['score'] ?? 0.0);
        } elseif ($pool !== []) {
            $overallScore = round(array_sum(array_map(fn (array $w): float => (float) $w['score'], $pool)) / count($pool), 2);
        }

        $verdict = $this->workloadEvaluator->scoreToVerdict($overallScore);
        $sorted = $workloads;
        usort($sorted, fn (array $a, array $b): int => $b['score'] <=> $a['score']);

        $best = array_map(fn (array $w): array => [
            'workload_code' => $w['workload_code'],
            'name' => $w['name'],
            'score' => $w['score'],
            'verdict' => $w['verdict'],
        ], array_slice($sorted, 0, 3));

        $worst = array_map(fn (array $w): array => [
            'workload_code' => $w['workload_code'],
            'name' => $w['name'],
            'score' => $w['score'],
            'verdict' => $w['verdict'],
        ], array_slice(array_reverse($sorted), 0, 3));

        $totalMsrp = (int) $components->sum(fn (HardwareComponent $c): int => (int) ($c->msrp_usd_cents ?? 0));
        $criticalBottlenecks = count(array_filter($bottlenecks, fn (array $b): bool => ($b['severity'] ?? '') === 'critical'));

        return [
            'overall_score' => $overallScore,
            'verdict' => $verdict,
            'is_compatible' => (bool) ($compatibility['is_compatible'] ?? false),
            'compatibility_status' => $compatibility['overall_status'] ?? 'unknown',
            'bottleneck_count' => count($bottlenecks),
            'critical_bottleneck_count' => $criticalBottlenecks,
            'total_msrp_usd_cents' => $totalMsrp,
            'best_workloads' => $best,
            'worst_workloads' => $worst,
        ];
    }

    /**
     * @param  Collection<int, HardwareComponent>  $components
     * @return array<int, array<string, mixed>>
     */
    private function formatComponents($components): array
    {
        return $components->map(fn (HardwareComponent $c): array => [
            'id' => $c->id,
            'type_code' => $c->resolveTypeCode(),
            'display_name' => $c->display_name,
            'slug' => $c->slug,
            'manufacturer' => $c->manufacturer?->name,
            'release_year' => $c->release_year,
            'msrp_usd_cents' => $c->msrp_usd_cents,
            'headline_score' => $c->list_summary_json['headline_score'] ?? null,
            'has_store_link' => $c->storeLinks->isNotEmpty(),
        ])->values()->all();
    }

    /**
     * @return array<int, string>
     */
    private function disclaimers(string $locale): array
    {
        if ($locale === 'ar') {
            return [
                'التقييمات مبنية على نماذج تحليلية ومقارنات معيارية وقد تختلف النتائج الفعلية حسب إعدادات البرامج ودرجة الحرارة.',
                'استهلاك الطاقة المقدر يعتمد على قيم TDP المصنعية وقد ترتفع الذروات اللحظية تحت الضغط الشديد.',
            ];
        }

        return [
            'Suitability scores are based on normalized benchmark models and rule weights; real-world results may vary by software version, drivers, and thermals.',
            'Estimated wattage is derived from manufacturer TDP ratings; transient power spikes may exceed sustained TDP.',
        ];
    }
}

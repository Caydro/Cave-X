<?php

namespace App\Modules\Suitability;

use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\Scoring\Services\ComponentScoringService;
use App\Modules\Suitability\Models\WorkloadProfile;
use App\Modules\Suitability\Models\WorkloadRequirement;
use Illuminate\Support\Collection;

class WorkloadEvaluatorService
{
    public const VERDICT_EXCELLENT = 'Excellent';

    public const VERDICT_GOOD = 'Good';

    public const VERDICT_ACCEPTABLE = 'Acceptable';

    public const VERDICT_LIMITED = 'Limited';

    public const VERDICT_NOT_RECOMMENDED = 'Not recommended';

    private const VERDICT_RANK = [
        self::VERDICT_NOT_RECOMMENDED => 0,
        self::VERDICT_LIMITED => 1,
        self::VERDICT_ACCEPTABLE => 2,
        self::VERDICT_GOOD => 3,
        self::VERDICT_EXCELLENT => 4,
    ];

    private const VERDICT_LABELS_AR = [
        self::VERDICT_EXCELLENT => 'ممتاز',
        self::VERDICT_GOOD => 'جيد',
        self::VERDICT_ACCEPTABLE => 'مقبول',
        self::VERDICT_LIMITED => 'محدود',
        self::VERDICT_NOT_RECOMMENDED => 'غير موصى به',
    ];

    public function __construct(
        private readonly ComponentScoringService $scoringService,
    ) {}

    /**
     * Evaluate a build against all active workloads (or a single workload code).
     *
     * @param  array<int, int>|Collection<int, HardwareComponent>  $componentsOrIds
     * @return array<int, array<string, mixed>>
     */
    public function evaluateAll(
        array|Collection $componentsOrIds,
        ?string $workloadCode = null,
        string $locale = 'en',
        ?int $scoringVersion = null
    ): array {
        $components = $this->resolveComponents($componentsOrIds);
        $version = $scoringVersion ?? (int) config('hkb.scoring_version', 1);
        $locale = $locale === 'ar' ? 'ar' : 'en';

        $metricBundle = $this->buildMetricBundle($components, $version);
        $facts = $this->extractBuildFacts($components, $metricBundle['scores']);

        $query = WorkloadProfile::query()
            ->with(['metricWeights', 'requirements'])
            ->where('is_active', true)
            ->orderByDesc('is_core_mvp')
            ->orderBy('id');

        if ($workloadCode !== null) {
            $query->where('code', $workloadCode);
        }

        $profiles = $query->get();

        $results = [];
        foreach ($profiles as $profile) {
            $results[] = $this->evaluateProfile($profile, $metricBundle, $facts, $locale);
        }

        return $results;
    }

    /**
     * Evaluate a build against a single workload code.
     *
     * @param  array<int, int>|Collection<int, HardwareComponent>  $componentsOrIds
     * @return array<string, mixed>|null
     */
    public function evaluateOne(
        array|Collection $componentsOrIds,
        string $workloadCode,
        string $locale = 'en',
        ?int $scoringVersion = null
    ): ?array {
        $results = $this->evaluateAll($componentsOrIds, $workloadCode, $locale, $scoringVersion);

        return $results[0] ?? null;
    }

    /**
     * @param  array<int, int>|Collection<int, HardwareComponent>  $componentsOrIds
     * @return Collection<int, HardwareComponent>
     */
    public function resolveComponents(array|Collection $componentsOrIds): Collection
    {
        if ($componentsOrIds instanceof Collection) {
            $componentsOrIds->loadMissing([
                'type:id,code',
                'cpuSpec',
                'gpuSpec',
                'motherboardSpec',
                'ramSpec',
                'storageSpec',
                'psuSpec',
                'caseSpec',
                'coolerSpec',
                'scores',
            ]);

            return $componentsOrIds;
        }

        $ids = array_values(array_unique(array_filter(array_map('intval', $componentsOrIds), fn (int $id): bool => $id > 0)));
        if ($ids === []) {
            return collect();
        }

        return HardwareComponent::query()
            ->with([
                'type:id,code',
                'cpuSpec',
                'gpuSpec',
                'motherboardSpec',
                'ramSpec',
                'storageSpec',
                'psuSpec',
                'caseSpec',
                'coolerSpec',
                'scores',
            ])
            ->whereIn('id', $ids)
            ->get();
    }

    /**
     * @param  Collection<int, HardwareComponent>  $components
     * @return array{scores: array<string, float>, confidences: array<string, string>}
     */
    private function buildMetricBundle(Collection $components, int $scoringVersion): array
    {
        $scores = [];
        $confidences = [];

        foreach ($components as $component) {
            $typeCode = $component->resolveTypeCode();
            if (! $typeCode || ! in_array($typeCode, ComponentScoringService::SCORED_TYPES, true)) {
                continue;
            }

            $componentScores = $component->scores
                ->where('scoring_version', $scoringVersion)
                ->keyBy('metric_key');

            if ($componentScores->isEmpty()) {
                $preview = $this->scoringService->previewComponent($component);
                foreach ($preview['metrics'] as $metricKey => $data) {
                    $this->mergeMetric($scores, $confidences, $metricKey, (float) $data['normalized_score'], $data['confidence']);
                }

                continue;
            }

            foreach ($componentScores as $metricKey => $scoreModel) {
                $this->mergeMetric(
                    $scores,
                    $confidences,
                    (string) $metricKey,
                    (float) $scoreModel->normalized_score,
                    (string) $scoreModel->confidence
                );
            }
        }

        return [
            'scores' => $scores,
            'confidences' => $confidences,
        ];
    }

    /**
     * @param  array<string, float>  $scores
     * @param  array<string, string>  $confidences
     */
    private function mergeMetric(
        array &$scores,
        array &$confidences,
        string $metricKey,
        float $value,
        string $confidence
    ): void {
        if (! isset($scores[$metricKey]) || $value > $scores[$metricKey]) {
            $scores[$metricKey] = $value;
            $confidences[$metricKey] = $confidence;
        }
    }

    /**
     * @param  Collection<int, HardwareComponent>  $components
     * @param  array<string, float>  $scores
     * @return array<string, float|int>
     */
    private function extractBuildFacts(Collection $components, array $scores): array
    {
        $cpu = $components->first(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'cpu');
        $gpu = $components->first(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'gpu');
        $rams = $components->filter(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'ram');
        $storages = $components->filter(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'storage');

        $ramGb = (float) $rams->sum(fn (HardwareComponent $r): float => (float) ($r->ramSpec?->capacity_gb ?? 0));
        $vramGb = (float) ($gpu?->gpuSpec?->vram_gb ?? 0);
        $hasDiscreteGpu = ($gpu !== null && ! ($gpu->gpuSpec?->is_integrated ?? false)) ? 1 : 0;
        $hasIgpu = ($cpu?->cpuSpec?->has_igpu ?? false) ? 1 : 0;

        $hasNvmeSsd = $storages->contains(fn (HardwareComponent $s): bool => $s->storageSpec?->kind === 'nvme') ? 1 : 0;
        $hasSsd = $storages->contains(fn (HardwareComponent $s): bool => in_array($s->storageSpec?->kind, ['nvme', 'sata_ssd'], true)) ? 1 : 0;
        $storageGb = (float) $storages->sum(fn (HardwareComponent $s): float => (float) ($s->storageSpec?->capacity_gb ?? 0));

        return [
            'ram_gb' => $ramGb,
            'vram_gb' => $vramGb,
            'cpu_cores' => (int) ($cpu?->cpuSpec?->cores ?? 0),
            'cpu_single_score' => $scores['cpu_single'] ?? 0.0,
            'cpu_multi_score' => $scores['cpu_multi'] ?? 0.0,
            'gpu_1080_score' => $scores['gpu_raster_1080'] ?? 0.0,
            'gpu_1440_score' => $scores['gpu_raster_1440'] ?? 0.0,
            'gpu_4k_score' => $scores['gpu_raster_4k'] ?? 0.0,
            'gpu_compute_score' => $scores['gpu_compute'] ?? 0.0,
            'has_discrete_gpu' => $hasDiscreteGpu,
            'cpu_or_igpu' => ($hasDiscreteGpu === 1 || $hasIgpu === 1) ? 1 : 0,
            'has_nvme_ssd' => $hasNvmeSsd,
            'has_ssd' => $hasSsd,
            'storage_gb' => $storageGb,
            'gpu_max_displays' => (int) ($gpu?->gpuSpec?->max_displays ?? ($hasIgpu === 1 ? 2 : 0)),
        ];
    }

    /**
     * @param  array{scores: array<string, float>, confidences: array<string, string>}  $metricBundle
     * @param  array<string, float|int>  $facts
     * @return array<string, mixed>
     */
    private function evaluateProfile(
        WorkloadProfile $profile,
        array $metricBundle,
        array $facts,
        string $locale
    ): array {
        $scores = $metricBundle['scores'];
        $confidences = $metricBundle['confidences'];

        $weightedSum = 0.0;
        $totalWeight = 0.0;
        $presentWeight = 0.0;
        $metricBreakdown = [];
        $confidenceCounts = ['measured' => 0, 'derived' => 0, 'estimated' => 0];

        foreach ($profile->metricWeights as $weightRow) {
            $metricKey = $weightRow->metric_key;
            $weight = (float) $weightRow->weight;
            $totalWeight += $weight;

            $hasMetric = array_key_exists($metricKey, $scores);
            $metricScore = $hasMetric ? (float) $scores[$metricKey] : 0.0;

            if ($hasMetric) {
                $presentWeight += $weight;
                $conf = $confidences[$metricKey] ?? 'derived';
                $confidenceCounts[$conf] = ($confidenceCounts[$conf] ?? 0) + 1;
            } else {
                $confidenceCounts['estimated']++;
            }

            $weightedSum += $metricScore * $weight;
            $metricBreakdown[] = [
                'metric_key' => $metricKey,
                'weight' => round($weight, 3),
                'score' => round($metricScore, 2),
                'present' => $hasMetric,
            ];
        }

        $rawScore = $totalWeight > 0 ? ($weightedSum / $totalWeight) : 0.0;

        $blockers = [];
        $majorFailures = [];
        $minorDeduction = 0.0;
        $weaknesses = [];
        $strengths = [];

        foreach ($profile->requirements as $req) {
            $actual = (float) ($facts[$req->requirement_key] ?? 0);
            $minVal = $req->min_value !== null ? (float) $req->min_value : null;
            $recVal = $req->recommended_value !== null ? (float) $req->recommended_value : null;
            $explanation = $locale === 'ar' ? ($req->explanation_ar ?: $req->explanation_en) : $req->explanation_en;

            if ($minVal !== null && $actual < $minVal) {
                $entry = [
                    'requirement_key' => $req->requirement_key,
                    'severity' => $req->severity,
                    'actual' => $actual,
                    'required_min' => $minVal,
                    'recommended' => $recVal,
                    'explanation_en' => $req->explanation_en,
                    'explanation_ar' => $req->explanation_ar,
                    'explanation' => $explanation,
                ];

                if ($req->severity === 'blocker') {
                    $blockers[] = $entry;
                    $weaknesses[] = [
                        'key' => $req->requirement_key,
                        'score' => 0.0,
                        'text' => $explanation,
                    ];
                } elseif ($req->severity === 'major') {
                    $majorFailures[] = $entry;
                    $weaknesses[] = [
                        'key' => $req->requirement_key,
                        'score' => 25.0,
                        'text' => $explanation,
                    ];
                } else {
                    $minorDeduction += 5.0;
                    $weaknesses[] = [
                        'key' => $req->requirement_key,
                        'score' => 45.0,
                        'text' => $explanation,
                    ];
                }
            } elseif ($recVal !== null && $actual < $recVal) {
                $weaknesses[] = [
                    'key' => $req->requirement_key,
                    'score' => 55.0,
                    'text' => $explanation,
                ];
            } elseif ($recVal !== null && $actual >= $recVal) {
                $strengths[] = [
                    'key' => $req->requirement_key,
                    'score' => 90.0,
                    'text' => $this->formatRequirementStrength($req, $locale),
                ];
            }
        }

        // Also include top-scoring and lowest-scoring weighted metrics in strengths/weaknesses
        foreach ($metricBreakdown as $item) {
            if (! $item['present']) {
                $weaknesses[] = [
                    'key' => $item['metric_key'],
                    'score' => 0.0,
                    'text' => $this->metricLabel($item['metric_key'], $locale, false),
                ];

                continue;
            }

            if ($item['score'] >= 75.0) {
                $strengths[] = [
                    'key' => $item['metric_key'],
                    'score' => $item['score'],
                    'text' => $this->metricLabel($item['metric_key'], $locale, true, $item['score']),
                ];
            } elseif ($item['score'] < 50.0) {
                $weaknesses[] = [
                    'key' => $item['metric_key'],
                    'score' => $item['score'],
                    'text' => $this->metricLabel($item['metric_key'], $locale, false, $item['score']),
                ];
            }
        }

        $finalScore = max(0.0, min(100.0, round($rawScore - $minorDeduction, 2)));

        if ($blockers !== []) {
            $finalScore = min($finalScore, 29.0);
        } elseif ($majorFailures !== []) {
            $finalScore = min($finalScore, 49.0);
        }

        $verdict = $this->scoreToVerdict($finalScore);

        if ($blockers !== []) {
            $verdict = self::VERDICT_NOT_RECOMMENDED;
        } elseif ($majorFailures !== [] && self::VERDICT_RANK[$verdict] > self::VERDICT_RANK[self::VERDICT_LIMITED]) {
            $verdict = self::VERDICT_LIMITED;
        }

        usort($strengths, fn (array $a, array $b): int => $b['score'] <=> $a['score']);
        usort($weaknesses, fn (array $a, array $b): int => $a['score'] <=> $b['score']);

        $topStrengths = array_values(array_slice(array_map(fn (array $s): string => $s['text'], $strengths), 0, 3));
        $topWeaknesses = array_values(array_slice(array_map(fn (array $w): string => $w['text'], $weaknesses), 0, 3));
        $topBlockers = array_values(array_slice($blockers, 0, 3));

        $completenessPct = $totalWeight > 0 ? round(($presentWeight / $totalWeight) * 100, 1) : 0.0;
        $confidence = $this->resolveConfidence($confidenceCounts, $completenessPct);

        return [
            'workload_code' => $profile->code,
            'name_en' => $profile->name_en,
            'name_ar' => $profile->name_ar,
            'name' => $locale === 'ar' ? $profile->name_ar : $profile->name_en,
            'is_core_mvp' => (bool) $profile->is_core_mvp,
            'score' => $finalScore,
            'verdict' => $verdict,
            'verdict_ar' => self::VERDICT_LABELS_AR[$verdict] ?? $verdict,
            'confidence' => $confidence,
            'data_completeness_pct' => $completenessPct,
            'strengths' => $topStrengths,
            'weaknesses' => $topWeaknesses,
            'blockers' => $topBlockers,
            'major_issues' => $majorFailures,
            'minor_deduction' => $minorDeduction,
            'metrics' => $metricBreakdown,
        ];
    }

    public function scoreToVerdict(float $score): string
    {
        return match (true) {
            $score >= 85.0 => self::VERDICT_EXCELLENT,
            $score >= 70.0 => self::VERDICT_GOOD,
            $score >= 50.0 => self::VERDICT_ACCEPTABLE,
            $score >= 30.0 => self::VERDICT_LIMITED,
            default => self::VERDICT_NOT_RECOMMENDED,
        };
    }

    /**
     * @param  array<string, int>  $counts
     */
    private function resolveConfidence(array $counts, float $completenessPct): string
    {
        if ($completenessPct < 60.0 || $counts['estimated'] > $counts['measured'] + $counts['derived']) {
            return 'estimated';
        }

        if ($counts['measured'] > 0 && $counts['derived'] === 0 && $counts['estimated'] === 0) {
            return 'measured';
        }

        return 'derived';
    }

    private function formatRequirementStrength(WorkloadRequirement $req, string $locale): string
    {
        $keyLabel = str_replace('_', ' ', $req->requirement_key);

        return $locale === 'ar'
            ? "يستوفي المتطلب الموصى به: {$keyLabel}"
            : "Meets recommended {$keyLabel} requirement";
    }

    private function metricLabel(string $metricKey, string $locale, bool $isStrength, ?float $score = null): string
    {
        $names = [
            'cpu_single' => ['en' => 'CPU single-core performance', 'ar' => 'أداء النواة الواحدة للمعالج'],
            'cpu_multi' => ['en' => 'CPU multi-core performance', 'ar' => 'أداء الأنوية المتعددة للمعالج'],
            'cpu_efficiency' => ['en' => 'CPU power efficiency', 'ar' => 'كفاءة استهلاك طاقة المعالج'],
            'gpu_raster_1080' => ['en' => '1080p GPU gaming performance', 'ar' => 'أداء كرت الشاشة بدقة 1080p'],
            'gpu_raster_1440' => ['en' => '1440p GPU gaming performance', 'ar' => 'أداء كرت الشاشة بدقة 1440p'],
            'gpu_raster_4k' => ['en' => '4K GPU gaming performance', 'ar' => 'أداء كرت الشاشة بدقة 4K'],
            'gpu_raytracing' => ['en' => 'GPU ray tracing capability', 'ar' => 'أداء تتبع الأشعة في كرت الشاشة'],
            'gpu_compute' => ['en' => 'GPU compute performance', 'ar' => 'أداء الحوسبة الرسومية'],
            'gpu_encode' => ['en' => 'Hardware video encoding', 'ar' => 'تسريع ترميز الفيديو'],
            'vram_capacity' => ['en' => 'GPU VRAM capacity', 'ar' => 'سعة ذاكرة كرت الشاشة VRAM'],
            'ram_capacity' => ['en' => 'System RAM capacity', 'ar' => 'سعة الذاكرة العشوائية RAM'],
            'ram_bandwidth' => ['en' => 'System RAM bandwidth', 'ar' => 'سرعة نقل البيانات للذاكرة'],
            'storage_seq' => ['en' => 'Sequential storage speed', 'ar' => 'سرعة القراءة المتسلسلة للتخزين'],
            'storage_random' => ['en' => 'Random storage IOPS', 'ar' => 'سرعة الاستجابة العشوائية للتخزين'],
            'storage_endurance' => ['en' => 'Storage endurance rating', 'ar' => 'عمر التحمل لوحدة التخزين'],
        ];

        $label = $names[$metricKey][$locale] ?? $metricKey;

        if ($score === null) {
            return $locale === 'ar'
                ? "بيانات غير متوفرة: {$label}"
                : "Missing component for {$label}";
        }

        $rounded = (int) round($score);

        if ($isStrength) {
            return $locale === 'ar'
                ? "قوة في {$label} ({$rounded}/100)"
                : "Strong {$label} ({$rounded}/100)";
        }

        return $locale === 'ar'
            ? "ضعف في {$label} ({$rounded}/100)"
            : "Weak {$label} ({$rounded}/100)";
    }
}

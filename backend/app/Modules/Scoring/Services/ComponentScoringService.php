<?php

namespace App\Modules\Scoring\Services;

use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\CpuSpec;
use App\Modules\HardwareCatalog\Models\GpuSpec;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\RamSpec;
use App\Modules\HardwareCatalog\Models\StorageSpec;
use App\Modules\HardwareCatalog\Services\ListSummaryBuilder;
use App\Modules\Scoring\Models\ArchitectureFactor;
use App\Modules\Scoring\Models\ComponentScore;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Cache;

class ComponentScoringService
{
    public const ARCH_CACHE_KEY = 'hkb:scoring:architecture_factors';

    /**
     * @var array<int, string>
     */
    public const SCORED_TYPES = ['cpu', 'gpu', 'ram', 'storage'];

    public function __construct(
        private readonly ScoreNormalizer $normalizer,
        private readonly ListSummaryBuilder $listSummaryBuilder,
    ) {}

    public static function clearArchitectureCache(): void
    {
        Cache::forget(self::ARCH_CACHE_KEY);
    }

    /**
     * Compute and persist derived scores for a single component, preserving 'measured' scores
     * and syncing hardware_components.list_summary_json['headline_score'].
     *
     * @return array<string, array{raw_value: float, normalized_score: float, confidence: string, preserved_measured: bool}>
     */
    public function scoreComponent(HardwareComponent $component, ?int $scoringVersion = null): array
    {
        $version = $scoringVersion ?? (int) config('hkb.scoring_version', 1);
        $typeCode = $component->resolveTypeCode();

        if (! $typeCode || ! in_array($typeCode, self::SCORED_TYPES, true)) {
            return [];
        }

        $typedSpec = $component->resolveTypedSpec();
        if (! $typedSpec) {
            return [];
        }

        $existingScores = ComponentScore::query()
            ->where('component_id', $component->id)
            ->where('scoring_version', $version)
            ->get()
            ->keyBy('metric_key');

        $computed = $this->previewComponent($component);
        $results = [];

        foreach ($computed['metrics'] as $metricKey => $data) {
            $existing = $existingScores->get($metricKey);

            if ($existing instanceof ComponentScore && $existing->confidence === 'measured') {
                $results[$metricKey] = [
                    'raw_value' => (float) ($existing->raw_value ?? $data['raw_value']),
                    'normalized_score' => (float) $existing->normalized_score,
                    'confidence' => 'measured',
                    'preserved_measured' => true,
                ];

                continue;
            }

            ComponentScore::query()->updateOrCreate(
                [
                    'component_id' => $component->id,
                    'metric_key' => $metricKey,
                    'scoring_version' => $version,
                ],
                [
                    'raw_value' => round($data['raw_value'], 3),
                    'normalized_score' => $data['normalized_score'],
                    'confidence' => $data['confidence'],
                    'source_id' => $component->source_id,
                ]
            );

            $results[$metricKey] = [
                'raw_value' => round($data['raw_value'], 3),
                'normalized_score' => $data['normalized_score'],
                'confidence' => $data['confidence'],
                'preserved_measured' => false,
            ];
        }

        $this->syncHeadlineScore($component, $typedSpec);

        return $results;
    }

    /**
     * Preview derived metrics for a component without writing to the database.
     *
     * @param  array<string, float>|null  $overrideFactors  Map of "type_code:architecture" => factor
     * @return array{type_code: string|null, metrics: array<string, array{raw_value: float, normalized_score: float, confidence: string}>}
     */
    public function previewComponent(HardwareComponent $component, ?array $overrideFactors = null): array
    {
        $typeCode = $component->resolveTypeCode();
        if (! $typeCode || ! in_array($typeCode, self::SCORED_TYPES, true)) {
            return ['type_code' => $typeCode, 'metrics' => []];
        }

        $typedSpec = $component->resolveTypedSpec();
        if (! $typedSpec) {
            return ['type_code' => $typeCode, 'metrics' => []];
        }

        $rawMetrics = match ($typeCode) {
            'cpu' => $typedSpec instanceof CpuSpec ? $this->computeCpuMetrics($component, $typedSpec, $overrideFactors) : [],
            'gpu' => $typedSpec instanceof GpuSpec ? $this->computeGpuMetrics($component, $typedSpec, $overrideFactors) : [],
            'ram' => $typedSpec instanceof RamSpec ? $this->computeRamMetrics($typedSpec) : [],
            'storage' => $typedSpec instanceof StorageSpec ? $this->computeStorageMetrics($typedSpec) : [],
            default => [],
        };

        $normalized = [];
        foreach ($rawMetrics as $metricKey => $entry) {
            $score = $this->normalizer->normalizeMetric($metricKey, $entry['raw_value']);
            if ($score === null) {
                continue;
            }

            $normalized[$metricKey] = [
                'raw_value' => round($entry['raw_value'], 3),
                'normalized_score' => $score,
                'confidence' => $entry['confidence'],
            ];
        }

        return [
            'type_code' => $typeCode,
            'metrics' => $normalized,
        ];
    }

    /**
     * Recalculate scores in chunks for all scored components (or a single type_code).
     *
     * @return array{processed: int, scores_written: int, scoring_version: int}
     */
    public function recalculateAll(?int $scoringVersion = null, ?string $typeCode = null, ?callable $onProgress = null): array
    {
        $version = $scoringVersion ?? (int) config('hkb.scoring_version', 1);
        $targetTypes = $typeCode !== null ? [$typeCode] : self::SCORED_TYPES;

        $typeIds = ComponentType::query()
            ->whereIn('code', $targetTypes)
            ->pluck('id')
            ->all();

        if ($typeIds === []) {
            return [
                'processed' => 0,
                'scores_written' => 0,
                'scoring_version' => $version,
            ];
        }

        $processed = 0;
        $scoresWritten = 0;

        HardwareComponent::query()
            ->whereIn('type_id', $typeIds)
            ->with(['type', 'cpuSpec', 'gpuSpec', 'ramSpec', 'storageSpec'])
            ->orderBy('id')
            ->chunkById(200, function ($components) use ($version, &$processed, &$scoresWritten, $onProgress): void {
                foreach ($components as $component) {
                    $result = $this->scoreComponent($component, $version);
                    $processed++;
                    foreach ($result as $entry) {
                        if (! $entry['preserved_measured']) {
                            $scoresWritten++;
                        }
                    }

                    if ($onProgress !== null) {
                        $onProgress($component, $result);
                    }
                }
            });

        return [
            'processed' => $processed,
            'scores_written' => $scoresWritten,
            'scoring_version' => $version,
        ];
    }

    /**
     * @param  array<string, float>|null  $overrideFactors
     * @return array<string, array{raw_value: float, confidence: string}>
     */
    private function computeCpuMetrics(HardwareComponent $component, CpuSpec $spec, ?array $overrideFactors): array
    {
        $metrics = [];
        $clockMhz = $spec->boost_clock_mhz ?? $spec->base_clock_mhz;

        if ($clockMhz === null || $clockMhz <= 0) {
            return [];
        }

        [$archFactor, $hasArch] = $this->resolveArchitectureFactor('cpu', $component->architecture, $overrideFactors);
        $clockGhz = $clockMhz / 1000.0;

        $metrics['cpu_single'] = [
            'raw_value' => $clockGhz * $archFactor,
            'confidence' => ($hasArch && $spec->boost_clock_mhz !== null) ? 'derived' : 'estimated',
        ];

        $cores = $spec->cores;
        if ($cores !== null && $cores > 0) {
            $pCores = $spec->performance_cores;
            $eCores = $spec->efficiency_cores;

            if ($pCores !== null && $eCores !== null && ($pCores + $eCores) > 0) {
                $effectiveCores = (float) $pCores + (0.55 * (float) $eCores);
            } else {
                $effectiveCores = (float) $cores;
            }

            $threads = $spec->threads;
            $smtFactor = 1.0;
            if ($threads !== null && $threads > $cores) {
                $smtFactor = 1.0 + (0.25 * min(1.0, ($threads - $cores) / max(1, $cores)));
            }

            $sustainedClockGhz = ($spec->base_clock_mhz !== null && $spec->boost_clock_mhz !== null)
                ? ((0.35 * $spec->base_clock_mhz + 0.65 * $spec->boost_clock_mhz) / 1000.0)
                : $clockGhz;

            $cpuMultiRaw = $sustainedClockGhz * $archFactor * $effectiveCores * $smtFactor;

            $metrics['cpu_multi'] = [
                'raw_value' => $cpuMultiRaw,
                'confidence' => $hasArch ? 'derived' : 'estimated',
            ];

            if ($spec->tdp_w !== null && $spec->tdp_w > 0) {
                $metrics['cpu_efficiency'] = [
                    'raw_value' => ($cpuMultiRaw / (float) $spec->tdp_w) * 100.0,
                    'confidence' => $hasArch ? 'derived' : 'estimated',
                ];
            }
        }

        return $metrics;
    }

    /**
     * @param  array<string, float>|null  $overrideFactors
     * @return array<string, array{raw_value: float, confidence: string}>
     */
    private function computeGpuMetrics(HardwareComponent $component, GpuSpec $spec, ?array $overrideFactors): array
    {
        $metrics = [];
        [$archFactor, $hasArch] = $this->resolveArchitectureFactor('gpu', $component->architecture, $overrideFactors);
        $clockMhz = $spec->boost_clock_mhz ?? $spec->base_clock_mhz;

        if ($spec->shader_units !== null && $spec->shader_units > 0 && $clockMhz !== null && $clockMhz > 0) {
            $computeRaw = ((float) $spec->shader_units * ($clockMhz / 1000.0) * $archFactor) / 1000.0;
            $bandwidth = $spec->memory_bandwidth_gbs !== null && $spec->memory_bandwidth_gbs > 0
                ? (float) $spec->memory_bandwidth_gbs
                : null;
            $vram = $spec->vram_gb !== null && $spec->vram_gb > 0
                ? (float) $spec->vram_gb
                : null;

            $metrics['gpu_compute'] = [
                'raw_value' => $computeRaw,
                'confidence' => $hasArch ? 'derived' : 'estimated',
            ];

            $metrics['gpu_raster_1080'] = [
                'raw_value' => $computeRaw * ($bandwidth !== null ? pow($bandwidth / 250.0, 0.15) : 1.0),
                'confidence' => ($hasArch && $bandwidth !== null) ? 'derived' : 'estimated',
            ];

            $metrics['gpu_raster_1440'] = [
                'raw_value' => $computeRaw * ($bandwidth !== null ? pow($bandwidth / 250.0, 0.25) : 1.0),
                'confidence' => ($hasArch && $bandwidth !== null) ? 'derived' : 'estimated',
            ];

            $metrics['gpu_raster_4k'] = [
                'raw_value' => $computeRaw
                    * ($bandwidth !== null ? pow($bandwidth / 250.0, 0.35) : 1.0)
                    * ($vram !== null ? min(1.15, pow($vram / 8.0, 0.10)) : 1.0),
                'confidence' => ($hasArch && $bandwidth !== null && $vram !== null) ? 'derived' : 'estimated',
            ];
        }

        if ($spec->rt_cores !== null && $spec->rt_cores > 0 && $clockMhz !== null && $clockMhz > 0) {
            $metrics['gpu_raytracing'] = [
                'raw_value' => (float) $spec->rt_cores * ($clockMhz / 1000.0) * $archFactor,
                'confidence' => $hasArch ? 'derived' : 'estimated',
            ];
        }

        if (is_string($spec->video_encoders) && trim($spec->video_encoders) !== '') {
            $enc = strtolower($spec->video_encoders);
            $encodeBase = 1.0;
            if (str_contains($enc, 'av1')) {
                $encodeBase += 0.5;
            }
            if (str_contains($enc, 'hevc') || str_contains($enc, 'h265') || str_contains($enc, 'h.265')) {
                $encodeBase += 0.3;
            }
            if (str_contains($enc, '2x') || str_contains($enc, 'dual')) {
                $encodeBase += 0.5;
            }

            $metrics['gpu_encode'] = [
                'raw_value' => $encodeBase * $archFactor,
                'confidence' => $hasArch ? 'derived' : 'estimated',
            ];
        }

        if ($spec->vram_gb !== null && $spec->vram_gb > 0) {
            $metrics['vram_capacity'] = [
                'raw_value' => (float) $spec->vram_gb,
                'confidence' => 'derived',
            ];
        }

        return $metrics;
    }

    /**
     * @return array<string, array{raw_value: float, confidence: string}>
     */
    private function computeRamMetrics(RamSpec $spec): array
    {
        $metrics = [];

        if ($spec->capacity_gb !== null && $spec->capacity_gb > 0) {
            $metrics['ram_capacity'] = [
                'raw_value' => (float) $spec->capacity_gb,
                'confidence' => 'derived',
            ];
        }

        if ($spec->speed_mts !== null && $spec->speed_mts > 0) {
            $channels = ($spec->modules ?? 1) >= 2 ? 2.0 : 1.0;
            $bandwidthGbs = ((float) $spec->speed_mts * 8.0 * $channels) / 1000.0;

            $metrics['ram_bandwidth'] = [
                'raw_value' => $bandwidthGbs,
                'confidence' => $spec->modules !== null ? 'derived' : 'estimated',
            ];
        }

        return $metrics;
    }

    /**
     * @return array<string, array{raw_value: float, confidence: string}>
     */
    private function computeStorageMetrics(StorageSpec $spec): array
    {
        $metrics = [];

        if ($spec->seq_read_mbs !== null && $spec->seq_read_mbs > 0) {
            $seqRaw = $spec->seq_write_mbs !== null && $spec->seq_write_mbs > 0
                ? (0.65 * (float) $spec->seq_read_mbs) + (0.35 * (float) $spec->seq_write_mbs)
                : (float) $spec->seq_read_mbs;

            $metrics['storage_seq'] = [
                'raw_value' => $seqRaw,
                'confidence' => $spec->seq_write_mbs !== null ? 'derived' : 'estimated',
            ];
        }

        if ($spec->rand_read_iops !== null && $spec->rand_read_iops > 0) {
            $randRaw = $spec->rand_write_iops !== null && $spec->rand_write_iops > 0
                ? (0.60 * (float) $spec->rand_read_iops) + (0.40 * (float) $spec->rand_write_iops)
                : (float) $spec->rand_read_iops;

            $metrics['storage_random'] = [
                'raw_value' => $randRaw,
                'confidence' => $spec->rand_write_iops !== null ? 'derived' : 'estimated',
            ];
        }

        if ($spec->endurance_tbw !== null && $spec->endurance_tbw > 0) {
            $metrics['storage_endurance'] = [
                'raw_value' => (float) $spec->endurance_tbw,
                'confidence' => 'derived',
            ];
        }

        return $metrics;
    }

    /**
     * @param  array<string, float>|null  $overrideFactors
     * @return array{0: float, 1: bool}
     */
    private function resolveArchitectureFactor(string $typeCode, ?string $architecture, ?array $overrideFactors = null): array
    {
        if (! is_string($architecture) || trim($architecture) === '') {
            return [1.0, false];
        }

        $key = strtolower($typeCode.':'.trim($architecture));

        if ($overrideFactors !== null && array_key_exists($key, $overrideFactors)) {
            return [(float) $overrideFactors[$key], true];
        }

        $factors = Cache::remember(self::ARCH_CACHE_KEY, now()->addHours(6), function (): array {
            return ArchitectureFactor::query()
                ->get(['type_code', 'architecture', 'ipc_or_efficiency_factor'])
                ->mapWithKeys(fn (ArchitectureFactor $factor): array => [
                    strtolower($factor->type_code.':'.trim($factor->architecture)) => (float) $factor->ipc_or_efficiency_factor,
                ])
                ->all();
        });

        if (array_key_exists($key, $factors)) {
            return [$factors[$key], true];
        }

        return [1.0, false];
    }

    private function syncHeadlineScore(HardwareComponent $component, Model $typedSpec): void
    {
        $component->unsetRelation('scores');
        $summary = $this->listSummaryBuilder->build($component, $typedSpec);

        $component->completeness_score = $summary['completeness_score'];
        $component->list_summary_json = $summary['list_summary_json'];
        $component->saveQuietly();
    }
}

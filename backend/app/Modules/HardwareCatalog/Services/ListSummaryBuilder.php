<?php

namespace App\Modules\HardwareCatalog\Services;

use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\Scoring\Models\ComponentScore;
use Illuminate\Database\Eloquent\Model;

class ListSummaryBuilder
{
    private const BASE_COMPLETENESS_FIELDS = [
        'family',
        'codename',
        'architecture',
        'segment',
        'release_year',
        'msrp_usd_cents',
        'image_path',
        'source_id',
    ];

    private const HEADLINE_METRIC_PRIORITY = [
        'overall',
        'gaming',
        'cpu_multi',
        'cpu_single',
        'gpu_raster_1440',
        'gpu_raster_1080',
        'ram_bandwidth',
        'ram_capacity',
        'storage_seq',
        'storage_random',
        'single_core',
        'multi_core',
    ];

    /**
     * Compute completeness_score (0..100) and build list_summary_json.
     *
     * @return array{completeness_score: int, list_summary_json: array{specs: array<string, mixed>, headline_score: array<string, mixed>|null}}
     */
    public function build(HardwareComponent $component, ?Model $typedSpec = null): array
    {
        $typedSpec ??= $component->resolveTypedSpec();

        return [
            'completeness_score' => $this->computeCompletenessScore($component, $typedSpec),
            'list_summary_json' => $this->buildListSummary($component, $typedSpec),
        ];
    }

    public function computeCompletenessScore(HardwareComponent $component, ?Model $typedSpec = null): int
    {
        $typedSpec ??= $component->resolveTypedSpec();

        $baseFilled = 0;
        foreach (self::BASE_COMPLETENESS_FIELDS as $field) {
            $value = $component->getAttribute($field);
            if ($this->isFilled($value)) {
                $baseFilled++;
            }
        }

        $baseScore = ($baseFilled / count(self::BASE_COMPLETENESS_FIELDS)) * 30;
        $specScore = 0.0;

        if ($typedSpec !== null) {
            $specFields = array_values(array_diff(
                $typedSpec->getFillable(),
                ['component_id', 'manufacturer_id', 'release_year']
            ));

            if (count($specFields) > 0) {
                $specFilled = 0;
                foreach ($specFields as $field) {
                    if ($this->isFilled($typedSpec->getAttribute($field))) {
                        $specFilled++;
                    }
                }
                $specScore = ($specFilled / count($specFields)) * 70;
            }
        }

        return max(0, min(100, (int) round($baseScore + $specScore)));
    }

    /**
     * Build list_summary_json containing up to 4 key specs and the headline score.
     *
     * @return array{specs: array<string, mixed>, headline_score: array<string, mixed>|null}
     */
    public function buildListSummary(HardwareComponent $component, ?Model $typedSpec = null): array
    {
        $typeCode = $component->resolveTypeCode();
        $typedSpec ??= $component->resolveTypedSpec();

        return [
            'specs' => $this->extractKeySpecs($typeCode, $typedSpec),
            'headline_score' => $this->resolveHeadlineScore($component),
        ];
    }

    /**
     * @return array<string, mixed>
     */
    private function extractKeySpecs(?string $typeCode, ?Model $typedSpec): array
    {
        if (! $typeCode || ! $typedSpec) {
            return [];
        }

        $specs = match ($typeCode) {
            'cpu' => [
                'socket' => $typedSpec->getAttribute('socket'),
                'cores' => $this->formatCpuCores($typedSpec),
                'boost_clock_mhz' => $typedSpec->getAttribute('boost_clock_mhz'),
                'tdp_w' => $typedSpec->getAttribute('tdp_w'),
            ],
            'gpu' => [
                'vram_gb' => $typedSpec->getAttribute('vram_gb'),
                'vram_type' => $typedSpec->getAttribute('vram_type'),
                'boost_clock_mhz' => $typedSpec->getAttribute('boost_clock_mhz'),
                'tdp_w' => $typedSpec->getAttribute('tdp_w'),
            ],
            'motherboard' => [
                'socket' => $typedSpec->getAttribute('socket'),
                'chipset' => $typedSpec->getAttribute('chipset'),
                'form_factor' => $typedSpec->getAttribute('form_factor'),
                'memory_type' => $typedSpec->getAttribute('memory_type'),
            ],
            'ram' => [
                'type' => $typedSpec->getAttribute('type'),
                'capacity_gb' => $typedSpec->getAttribute('capacity_gb'),
                'speed_mts' => $typedSpec->getAttribute('speed_mts'),
                'cas_latency' => $typedSpec->getAttribute('cas_latency'),
            ],
            'storage' => [
                'kind' => $typedSpec->getAttribute('kind'),
                'capacity_gb' => $typedSpec->getAttribute('capacity_gb'),
                'interface' => $typedSpec->getAttribute('interface'),
                'seq_read_mbs' => $typedSpec->getAttribute('seq_read_mbs'),
            ],
            'psu' => [
                'wattage' => $typedSpec->getAttribute('wattage'),
                'efficiency_rating' => $typedSpec->getAttribute('efficiency_rating'),
                'modular' => $typedSpec->getAttribute('modular'),
                'form_factor' => $typedSpec->getAttribute('form_factor'),
            ],
            'case' => [
                'form_factors_supported' => $typedSpec->getAttribute('form_factors_supported'),
                'max_gpu_length_mm' => $typedSpec->getAttribute('max_gpu_length_mm'),
                'max_cooler_height_mm' => $typedSpec->getAttribute('max_cooler_height_mm'),
                'fans_included' => $typedSpec->getAttribute('fans_included'),
            ],
            'cooler' => [
                'kind' => $typedSpec->getAttribute('kind'),
                'tdp_rating_w' => $typedSpec->getAttribute('tdp_rating_w'),
                'size_mm' => $typedSpec->getAttribute('radiator_size_mm') ?? $typedSpec->getAttribute('height_mm'),
                'fan_size_mm' => $typedSpec->getAttribute('fan_size_mm'),
            ],
            'monitor' => [
                'size_in' => $typedSpec->getAttribute('size_in'),
                'resolution' => $typedSpec->getAttribute('resolution'),
                'refresh_hz' => $typedSpec->getAttribute('refresh_hz'),
                'panel_type' => $typedSpec->getAttribute('panel_type'),
            ],
            'laptop' => [
                'category' => $typedSpec->getAttribute('category'),
                'screen_size_in' => $typedSpec->getAttribute('screen_size_in'),
                'resolution' => $typedSpec->getAttribute('resolution'),
                'weight_kg' => $typedSpec->getAttribute('weight_kg'),
            ],
            default => [],
        };

        return array_filter($specs, fn ($value) => $this->isFilled($value));
    }

    private function formatCpuCores(Model $cpuSpec): ?string
    {
        $cores = $cpuSpec->getAttribute('cores');
        $threads = $cpuSpec->getAttribute('threads');

        if ($cores === null) {
            return null;
        }

        return $threads !== null ? "{$cores}C / {$threads}T" : "{$cores}C";
    }

    /**
     * @return array{metric_key: string, score: float, confidence: string}|null
     */
    private function resolveHeadlineScore(HardwareComponent $component): ?array
    {
        if (! $component->exists && ! $component->relationLoaded('scores')) {
            return null;
        }

        $scores = $component->relationLoaded('scores')
            ? $component->scores
            : $component->scores()->orderByDesc('scoring_version')->get();

        if ($scores->isEmpty()) {
            return null;
        }

        $latestVersion = $scores->max('scoring_version');
        $latestScores = $scores->where('scoring_version', $latestVersion);

        $headline = null;
        foreach (self::HEADLINE_METRIC_PRIORITY as $metricKey) {
            $match = $latestScores->firstWhere('metric_key', $metricKey);
            if ($match instanceof ComponentScore) {
                $headline = $match;
                break;
            }
        }

        if ($headline === null) {
            $headline = $latestScores->sortByDesc('normalized_score')->first();
        }

        if (! $headline instanceof ComponentScore) {
            return null;
        }

        return [
            'metric_key' => $headline->metric_key,
            'score' => (float) $headline->normalized_score,
            'confidence' => $headline->confidence,
        ];
    }

    private function isFilled(mixed $value): bool
    {
        if ($value === null) {
            return false;
        }

        if (is_string($value) && trim($value) === '') {
            return false;
        }

        return true;
    }
}

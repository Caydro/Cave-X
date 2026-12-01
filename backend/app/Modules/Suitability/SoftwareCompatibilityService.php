<?php

namespace App\Modules\Suitability;

use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\LaptopConfiguration;
use App\Modules\HardwareCatalog\Services\SignedCursorPaginator;
use App\Modules\Scoring\Services\ComponentScoringService;
use App\Modules\Suitability\Models\SoftwareRequirement;
use App\Modules\Suitability\Models\SoftwareTitle;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\ModelNotFoundException;

class SoftwareCompatibilityService
{
    private const TIER_ORDER = ['minimum', 'recommended', 'high', 'ultra'];

    public function __construct(
        private readonly SignedCursorPaginator $paginator,
        private readonly WorkloadEvaluatorService $workloadEvaluator,
        private readonly ComponentScoringService $scoringService,
    ) {}

    /**
     * List software titles with cursor pagination and optional kind/search filters.
     *
     * @return array{
     *     items: array<int, array<string, mixed>>,
     *     meta: array{next_cursor: string|null, prev_cursor: string|null, has_more: bool, limit: int}
     * }
     */
    public function listSoftware(
        ?string $kind = null,
        ?string $search = null,
        ?string $cursor = null,
        int $limit = SignedCursorPaginator::DEFAULT_LIMIT,
    ): array {
        $query = SoftwareTitle::query()
            ->with([
                'workload:id,code,name_en,name_ar',
                'requirements' => fn ($q) => $q->orderByRaw("CASE tier WHEN 'minimum' THEN 1 WHEN 'recommended' THEN 2 WHEN 'high' THEN 3 WHEN 'ultra' THEN 4 ELSE 5 END"),
            ]);

        if ($kind !== null && $kind !== '') {
            $query->where('kind', $kind);
        }

        if ($search !== null && trim($search) !== '') {
            $term = trim($search);
            $like = '%'.str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], $term).'%';
            $query->where(function (Builder $q) use ($like): void {
                $q->where('name', 'LIKE', $like)
                    ->orWhere('vendor', 'LIKE', $like);
            });
        }

        $page = $this->paginator->paginate(
            query: $query,
            cursor: $cursor,
            limit: $limit,
            sortColumn: 'name',
            sortDirection: 'asc',
            idColumn: 'id',
        );

        $items = $page['items']->map(fn (SoftwareTitle $title): array => [
            'id' => (int) $title->id,
            'name' => $title->name,
            'kind' => $title->kind,
            'vendor' => $title->vendor,
            'release_year' => $title->release_year !== null ? (int) $title->release_year : null,
            'workload' => $title->workload ? [
                'id' => (int) $title->workload->id,
                'code' => $title->workload->code,
                'name_en' => $title->workload->name_en,
                'name_ar' => $title->workload->name_ar,
            ] : null,
            'requirements' => $title->requirements->map(fn (SoftwareRequirement $req): array => [
                'tier' => $req->tier,
                'target_resolution' => $req->target_resolution,
                'target_fps' => $req->target_fps,
                'min_cpu_single' => $req->min_cpu_single,
                'min_cpu_multi' => $req->min_cpu_multi,
                'min_gpu_score' => $req->min_gpu_score,
                'min_vram_gb' => $req->min_vram_gb,
                'min_ram_gb' => $req->min_ram_gb,
                'storage_gb' => $req->storage_gb,
                'needs_ssd' => $req->needs_ssd,
            ])->values()->all(),
        ])->values()->all();

        return [
            'items' => $items,
            'meta' => $page['meta'],
        ];
    }

    /**
     * Evaluate a desktop build or laptop configuration against software titles.
     *
     * @param  array<int, int>  $componentIds
     * @param  array<int, int>|null  $softwareIds
     * @return array<string, mixed>
     */
    public function evaluate(
        array $componentIds = [],
        ?int $laptopConfigurationId = null,
        ?array $softwareIds = null,
        ?string $tier = null,
        string $locale = 'en',
        ?int $limit = null,
    ): array {
        $locale = $locale === 'ar' ? 'ar' : 'en';
        $profile = $this->resolveHardwareProfile($componentIds, $laptopConfigurationId);

        $query = SoftwareTitle::query()
            ->with([
                'workload:id,code,name_en,name_ar',
                'requirements',
            ])
            ->orderBy('name');

        if ($softwareIds !== null && $softwareIds !== []) {
            $query->whereIn('id', array_map('intval', $softwareIds));
        }

        if ($limit !== null && $limit > 0) {
            $query->limit($limit);
        }

        $titles = $query->get();

        $results = $titles->map(function (SoftwareTitle $title) use ($profile, $tier): array {
            $reqsByTier = $title->requirements->keyBy('tier');
            $tiersEvaluated = [];
            $bestPlayableTier = null;

            foreach (self::TIER_ORDER as $tierName) {
                if ($tier !== null && $tier !== $tierName) {
                    continue;
                }

                $req = $reqsByTier->get($tierName);
                if (! $req instanceof SoftwareRequirement) {
                    continue;
                }

                $eval = $this->evaluateRequirement($profile, $req);
                $tiersEvaluated[$tierName] = $eval;

                if (in_array($eval['verdict'], ['pass', 'marginal'], true)) {
                    $bestPlayableTier = $tierName;
                }
            }

            $primaryVerdict = $tiersEvaluated['recommended']['verdict']
                ?? $tiersEvaluated['minimum']['verdict']
                ?? ($tiersEvaluated !== [] ? reset($tiersEvaluated)['verdict'] : 'pass');

            return [
                'software_id' => (int) $title->id,
                'name' => $title->name,
                'kind' => $title->kind,
                'vendor' => $title->vendor,
                'release_year' => $title->release_year !== null ? (int) $title->release_year : null,
                'verdict' => $primaryVerdict,
                'best_playable_tier' => $bestPlayableTier,
                'tiers' => $tiersEvaluated,
            ];
        })->values()->all();

        $summary = [
            'total_evaluated' => count($results),
            'pass_count' => count(array_filter($results, fn (array $r): bool => $r['verdict'] === 'pass')),
            'marginal_count' => count(array_filter($results, fn (array $r): bool => $r['verdict'] === 'marginal')),
            'fail_count' => count(array_filter($results, fn (array $r): bool => $r['verdict'] === 'fail')),
        ];

        return [
            'hardware_profile' => $profile,
            'summary' => $summary,
            'results' => $results,
            'locale' => $locale,
        ];
    }

    /**
     * @param  array<int, int>  $componentIds
     * @return array<string, mixed>
     */
    private function resolveHardwareProfile(array $componentIds, ?int $laptopConfigurationId): array
    {
        if ($laptopConfigurationId !== null) {
            $config = LaptopConfiguration::query()
                ->with([
                    'laptop.component',
                    'cpu' => fn ($q) => $q->with(['type:id,code', 'cpuSpec', 'scores']),
                    'gpu' => fn ($q) => $q->with(['type:id,code', 'gpuSpec', 'scores']),
                ])
                ->find($laptopConfigurationId);

            if (! $config) {
                throw (new ModelNotFoundException)->setModel(LaptopConfiguration::class, [$laptopConfigurationId]);
            }

            $cpuScores = $this->extractScoresForComponent($config->cpu);
            $gpuScores = $this->extractScoresForComponent($config->gpu);

            return [
                'source_type' => 'laptop_configuration',
                'laptop_configuration_id' => (int) $config->id,
                'laptop_name' => $config->laptop?->component?->display_name,
                'cpu_single' => (float) ($cpuScores['cpu_single'] ?? 0.0),
                'cpu_multi' => (float) ($cpuScores['cpu_multi'] ?? 0.0),
                'gpu_score' => (float) ($gpuScores['gpu_raster_1080'] ?? $gpuScores['gpu_compute'] ?? 15.0),
                'vram_gb' => (float) ($config->gpu?->gpuSpec?->vram_gb ?? 0.0),
                'ram_gb' => (int) $config->ram_gb,
                'storage_gb' => (int) $config->storage_gb,
                'has_ssd' => in_array(strtolower((string) $config->storage_kind), ['nvme', 'sata_ssd', 'ssd'], true),
            ];
        }

        $components = $this->workloadEvaluator->resolveComponents($componentIds);

        $cpu = $components->first(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'cpu');
        $gpu = $components->first(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'gpu');
        $rams = $components->filter(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'ram');
        $storages = $components->filter(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'storage');

        $cpuScores = $this->extractScoresForComponent($cpu);
        $gpuScores = $this->extractScoresForComponent($gpu);

        $hasIgpu = (bool) ($cpu?->cpuSpec?->has_igpu ?? false);
        $defaultGpuScore = $hasIgpu ? 15.0 : 0.0;

        return [
            'source_type' => 'build_components',
            'laptop_configuration_id' => null,
            'component_ids' => $components->pluck('id')->map(fn ($id): int => (int) $id)->values()->all(),
            'cpu_single' => (float) ($cpuScores['cpu_single'] ?? 0.0),
            'cpu_multi' => (float) ($cpuScores['cpu_multi'] ?? 0.0),
            'gpu_score' => (float) ($gpuScores['gpu_raster_1080'] ?? $gpuScores['gpu_compute'] ?? $defaultGpuScore),
            'vram_gb' => (float) ($gpu?->gpuSpec?->vram_gb ?? 0.0),
            'ram_gb' => (int) $rams->sum(fn (HardwareComponent $r): int => (int) ($r->ramSpec?->capacity_gb ?? 0)),
            'storage_gb' => (int) $storages->sum(fn (HardwareComponent $s): int => (int) ($s->storageSpec?->capacity_gb ?? 0)),
            'has_ssd' => $storages->contains(
                fn (HardwareComponent $s): bool => in_array($s->storageSpec?->kind, ['nvme', 'sata_ssd'], true)
            ),
        ];
    }

    /**
     * @return array<string, float>
     */
    private function extractScoresForComponent(?HardwareComponent $component): array
    {
        if (! $component) {
            return [];
        }

        $version = (int) config('hkb.scoring_version', 1);
        $stored = $component->scores
            ->where('scoring_version', $version)
            ->pluck('normalized_score', 'metric_key')
            ->map(fn ($v): float => (float) $v)
            ->all();

        if ($stored !== []) {
            return $stored;
        }

        $preview = $this->scoringService->previewComponent($component);
        $result = [];
        foreach ($preview['metrics'] ?? [] as $key => $data) {
            $result[(string) $key] = (float) $data['normalized_score'];
        }

        return $result;
    }

    /**
     * @param  array<string, mixed>  $profile
     * @return array<string, mixed>
     */
    private function evaluateRequirement(array $profile, SoftwareRequirement $req): array
    {
        $deltas = [
            'cpu_single' => $req->min_cpu_single !== null ? round((float) $profile['cpu_single'] - (float) $req->min_cpu_single, 2) : null,
            'cpu_multi' => $req->min_cpu_multi !== null ? round((float) $profile['cpu_multi'] - (float) $req->min_cpu_multi, 2) : null,
            'gpu_score' => $req->min_gpu_score !== null ? round((float) $profile['gpu_score'] - (float) $req->min_gpu_score, 2) : null,
            'vram_gb' => $req->min_vram_gb !== null ? round((float) $profile['vram_gb'] - (float) $req->min_vram_gb, 1) : null,
            'ram_gb' => $req->min_ram_gb !== null ? (int) $profile['ram_gb'] - (int) $req->min_ram_gb : null,
            'storage_gb' => $req->storage_gb !== null ? (int) $profile['storage_gb'] - (int) $req->storage_gb : null,
        ];

        $ssdMet = ! ($req->needs_ssd ?? false) || (bool) $profile['has_ssd'];

        $hasFail = false;
        $hasMarginal = false;

        foreach (['cpu_single', 'cpu_multi', 'gpu_score'] as $scoreKey) {
            if ($deltas[$scoreKey] !== null && $deltas[$scoreKey] < 0) {
                if ($deltas[$scoreKey] >= -8.0) {
                    $hasMarginal = true;
                } else {
                    $hasFail = true;
                }
            }
        }

        if ($deltas['vram_gb'] !== null && $deltas['vram_gb'] < 0) {
            if ($deltas['vram_gb'] >= -1.0) {
                $hasMarginal = true;
            } else {
                $hasFail = true;
            }
        }

        if ($deltas['ram_gb'] !== null && $deltas['ram_gb'] < 0) {
            $hasFail = true;
        }

        if ($deltas['storage_gb'] !== null && $deltas['storage_gb'] < 0) {
            $hasFail = true;
        }

        if (! $ssdMet) {
            $hasMarginal = true;
        }

        $verdict = match (true) {
            $hasFail => 'fail',
            $hasMarginal => 'marginal',
            default => 'pass',
        };

        return [
            'tier' => $req->tier,
            'verdict' => $verdict,
            'target_resolution' => $req->target_resolution,
            'target_fps' => $req->target_fps,
            'ssd_met' => $ssdMet,
            'deltas' => $deltas,
        ];
    }
}

<?php

namespace App\Modules\Suitability;

use App\Modules\Compatibility\CompatibilityCheckerService;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\Scoring\Services\ComponentScoringService;
use Illuminate\Support\Collection;

class BottleneckAnalyzerService
{
    public function __construct(
        private readonly ComponentScoringService $scoringService,
        private readonly CompatibilityCheckerService $compatibilityChecker,
        private readonly WorkloadEvaluatorService $workloadEvaluator,
    ) {}

    /**
     * Analyze a build for hardware bottlenecks and return localized warnings & suggested fixes.
     *
     * @param  array<int, int>|Collection<int, HardwareComponent>  $componentsOrIds
     * @return array<int, array<string, mixed>>
     */
    public function analyze(
        array|Collection $componentsOrIds,
        string $locale = 'en',
        ?int $scoringVersion = null,
        ?array $compatibilityResult = null
    ): array {
        $components = $this->workloadEvaluator->resolveComponents($componentsOrIds);
        $locale = $locale === 'ar' ? 'ar' : 'en';
        $version = $scoringVersion ?? (int) config('hkb.scoring_version', 1);

        $cpu = $components->first(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'cpu');
        $gpu = $components->first(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'gpu');
        $rams = $components->filter(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'ram');
        $storages = $components->filter(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'storage');
        $psu = $components->first(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'psu');
        $cooler = $components->first(fn (HardwareComponent $c): bool => $c->resolveTypeCode() === 'cooler');

        $bottlenecks = [];

        // 1. CPU / GPU Imbalance
        if ($cpu && $gpu && ! ($gpu->gpuSpec?->is_integrated ?? false)) {
            $cpuScore = $this->getAverageScore($cpu, ['cpu_single', 'cpu_multi'], $version);
            $gpuScore = $this->getAverageScore($gpu, ['gpu_raster_1080', 'gpu_raster_1440'], $version);

            if ($cpuScore !== null && $gpuScore !== null) {
                $diff = $gpuScore - $cpuScore;
                if ($diff >= 25.0) {
                    $severity = $diff >= 40.0 ? 'critical' : 'warning';
                    $bottlenecks[] = $this->makeItem(
                        code: 'cpu_bottleneck',
                        severity: $severity,
                        componentType: 'cpu',
                        locale: $locale,
                        messageEn: sprintf('CPU (%s) is significantly weaker than GPU (%s), limiting gaming and frame-time performance.', $cpu->display_name, $gpu->display_name),
                        messageAr: sprintf('المعالج (%s) أضعف بشكل ملحوظ من كرت الشاشة (%s)، مما يحد من الأداء واستقرار الإطارات.', $cpu->display_name, $gpu->display_name),
                        fixEn: 'Upgrade to a higher-tier CPU with stronger single-core and multi-core performance.',
                        fixAr: 'قم بترقية المعالج إلى فئة أعلى بأداء أقوى للنواة الواحدة والأنوية المتعددة.',
                        meta: ['cpu_score' => round($cpuScore, 1), 'gpu_score' => round($gpuScore, 1), 'gap' => round($diff, 1)],
                    );
                } elseif ($diff <= -25.0) {
                    $absDiff = abs($diff);
                    $severity = $absDiff >= 40.0 ? 'critical' : 'warning';
                    $bottlenecks[] = $this->makeItem(
                        code: 'gpu_bottleneck',
                        severity: $severity,
                        componentType: 'gpu',
                        locale: $locale,
                        messageEn: sprintf('GPU (%s) is significantly weaker than CPU (%s), leaving CPU performance underutilized in graphics workloads.', $gpu->display_name, $cpu->display_name),
                        messageAr: sprintf('كرت الشاشة (%s) أضعف بشكل ملحوظ من المعالج (%s)، مما يحد من الأداء الرسومي.', $gpu->display_name, $cpu->display_name),
                        fixEn: 'Upgrade to a faster GPU to match your CPU capability.',
                        fixAr: 'قم بترقية كرت الشاشة إلى فئة أعلى تتناسب مع قوة المعالج.',
                        meta: ['cpu_score' => round($cpuScore, 1), 'gpu_score' => round($gpuScore, 1), 'gap' => round($absDiff, 1)],
                    );
                }
            }
        }

        // 2. Low RAM
        if ($rams->isNotEmpty()) {
            $totalRamGb = (int) $rams->sum(fn (HardwareComponent $r): int => (int) ($r->ramSpec?->capacity_gb ?? 0));
            if ($totalRamGb > 0 && $totalRamGb < 16) {
                $severity = $totalRamGb < 8 ? 'critical' : 'warning';
                $bottlenecks[] = $this->makeItem(
                    code: 'low_ram',
                    severity: $severity,
                    componentType: 'ram',
                    locale: $locale,
                    messageEn: "Total system RAM ({$totalRamGb} GB) is below the 16 GB sweet spot for modern gaming and multitasking.",
                    messageAr: "سعة الذاكرة العشوائية ({$totalRamGb} جيجابايت) أقل من 16 جيجابايت الموصى بها للألعاب وتعدد المهام.",
                    fixEn: 'Upgrade to at least 16 GB (2x8 GB) or 32 GB (2x16 GB) of RAM.',
                    fixAr: 'قم بالترقية إلى 16 جيجابايت (2×8) أو 32 جيجابايت (2×16) من الذاكرة العشوائية.',
                    meta: ['ram_gb' => $totalRamGb],
                );
            }

            // 3. Single-channel RAM
            $totalModules = (int) $rams->sum(fn (HardwareComponent $r): int => (int) ($r->ramSpec?->modules ?? 0));
            if ($totalModules === 1) {
                $bottlenecks[] = $this->makeItem(
                    code: 'single_channel_ram',
                    severity: 'warning',
                    componentType: 'ram',
                    locale: $locale,
                    messageEn: 'Single-channel RAM configuration detected (1 module), halving memory bandwidth.',
                    messageAr: 'الذاكرة تعمل بقناة واحدة (شريحة واحدة)، مما يقلل عرض النطاق الترددي للذاكرة إلى النصف.',
                    fixEn: 'Use a dual-channel kit (2 matched RAM modules) to unlock full memory bandwidth.',
                    fixAr: 'استخدم طقم ذاكرة ثنائي القناة (شريحتين متطابقتين) للاستفادة من كامل سرعة الذاكرة.',
                    meta: ['modules' => $totalModules],
                );
            }
        }

        // 4. Low VRAM
        if ($gpu && ! ($gpu->gpuSpec?->is_integrated ?? false)) {
            $vramGb = $gpu->gpuSpec?->vram_gb;
            if ($vramGb !== null && (float) $vramGb < 8.0) {
                $severity = (float) $vramGb < 4.0 ? 'critical' : 'warning';
                $bottlenecks[] = $this->makeItem(
                    code: 'low_vram',
                    severity: $severity,
                    componentType: 'gpu',
                    locale: $locale,
                    messageEn: "GPU VRAM ({$vramGb} GB) may cause texture stuttering or limits in modern 1080p/1440p games and creative apps.",
                    messageAr: "ذاكرة كرت الشاشة ({$vramGb} جيجابايت) قد تسبب تقطيعاً أو محدودية في الألعاب وبرامج التصميم الحديثة.",
                    fixEn: 'Consider a GPU with 8 GB or 12+ GB VRAM for modern workloads.',
                    fixAr: 'يُفضل اختيار كرت شاشة بذاكرة 8 جيجابايت أو 12+ جيجابايت VRAM.',
                    meta: ['vram_gb' => (float) $vramGb],
                );
            }
        }

        // 5. Slow Boot Drive
        if ($storages->isNotEmpty()) {
            $hasSsd = $storages->contains(
                fn (HardwareComponent $s): bool => in_array($s->storageSpec?->kind, ['nvme', 'sata_ssd'], true)
            );
            if (! $hasSsd) {
                $bottlenecks[] = $this->makeItem(
                    code: 'slow_boot_drive',
                    severity: 'warning',
                    componentType: 'storage',
                    locale: $locale,
                    messageEn: 'No SSD detected; booting from an HDD causes slow OS startup, sluggish app launches, and long load times.',
                    messageAr: 'لا يوجد قرص SSD؛ الاعتماد على قرص HDD فقط يسبب بطء إقلاع النظام وتشغيل البرامج.',
                    fixEn: 'Add an NVMe M.2 SSD (or SATA SSD) as your primary OS and application drive.',
                    fixAr: 'أضف قرص NVMe M.2 SSD (أو SATA SSD) كقرص أساسي للنظام والبرامج.',
                );
            }
        }

        // 6. PSU Headroom < 15%
        $compat = $compatibilityResult ?? $this->compatibilityChecker->check($components->pluck('id')->all());
        $estimatedWattage = (int) ($compat['estimated_wattage'] ?? 0);
        $psuWattage = (int) ($psu?->psuSpec?->wattage ?? 0);

        if ($psuWattage > 0 && $estimatedWattage > 0) {
            $headroomRatio = ($psuWattage - $estimatedWattage) / $psuWattage;
            if ($headroomRatio < 0.15) {
                $headroomPct = round($headroomRatio * 100, 1);
                $severity = $headroomRatio < 0.05 ? 'critical' : 'warning';
                $recommendedW = (int) ceil($estimatedWattage * 1.25);

                $bottlenecks[] = $this->makeItem(
                    code: 'psu_headroom_low',
                    severity: $severity,
                    componentType: 'psu',
                    locale: $locale,
                    messageEn: "PSU headroom is only {$headroomPct}% ({$psuWattage}W PSU vs {$estimatedWattage}W estimated load), below the 15% safety margin.",
                    messageAr: "هامش أمان مزود الطاقة {$headroomPct}% فقط ({$psuWattage} واط مقابل استهلاك متوقع {$estimatedWattage} واط)، وهو أقل من 15%.",
                    fixEn: "Upgrade to a {$recommendedW}W+ PSU for safe transient load handling and efficiency.",
                    fixAr: "قم بترقية مزود الطاقة إلى {$recommendedW} واط فأكثر لضمان الأمان والكفاءة.",
                    meta: ['psu_wattage' => $psuWattage, 'estimated_wattage' => $estimatedWattage, 'headroom_pct' => $headroomPct],
                );
            }
        }

        // 7. Cooler TDP Mismatch
        $cpuTdp = $cpu?->cpuSpec?->tdp_w;
        $coolerTdp = $cooler?->coolerSpec?->tdp_rating_w;
        if ($cpuTdp !== null && $coolerTdp !== null && $coolerTdp < $cpuTdp) {
            $severity = $coolerTdp < ($cpuTdp * 0.85) ? 'critical' : 'warning';
            $bottlenecks[] = $this->makeItem(
                code: 'cooler_tdp_mismatch',
                severity: $severity,
                componentType: 'cooler',
                locale: $locale,
                messageEn: "CPU cooler rated for {$coolerTdp}W TDP is below the CPU's {$cpuTdp}W TDP, risking thermal throttling.",
                messageAr: "قدرة المبرد ({$coolerTdp} واط) أقل من استهلاك المعالج الحراري ({$cpuTdp} واط)، مما قد يسبب ارتفاع الحرارة وتقليل الأداء.",
                fixEn: "Upgrade to a CPU cooler rated for at least {$cpuTdp}W TDP.",
                fixAr: "قم بترقية مبرد المعالج إلى مبرد يتحمل {$cpuTdp} واط على الأقل.",
                meta: ['cpu_tdp_w' => $cpuTdp, 'cooler_tdp_rating_w' => $coolerTdp],
            );
        }

        return $bottlenecks;
    }

    /**
     * @param  array<int, string>  $metricKeys
     */
    private function getAverageScore(HardwareComponent $component, array $metricKeys, int $scoringVersion): ?float
    {
        $scores = $component->scores
            ->where('scoring_version', $scoringVersion)
            ->keyBy('metric_key');

        if ($scores->isEmpty()) {
            $preview = $this->scoringService->previewComponent($component);
            $values = [];
            foreach ($metricKeys as $key) {
                if (isset($preview['metrics'][$key]['normalized_score'])) {
                    $values[] = (float) $preview['metrics'][$key]['normalized_score'];
                }
            }

            return $values !== [] ? array_sum($values) / count($values) : null;
        }

        $values = [];
        foreach ($metricKeys as $key) {
            $row = $scores->get($key);
            if ($row !== null) {
                $values[] = (float) $row->normalized_score;
            }
        }

        return $values !== [] ? array_sum($values) / count($values) : null;
    }

    /**
     * @param  array<string, mixed>  $meta
     * @return array<string, mixed>
     */
    private function makeItem(
        string $code,
        string $severity,
        string $componentType,
        string $locale,
        string $messageEn,
        string $messageAr,
        string $fixEn,
        string $fixAr,
        array $meta = []
    ): array {
        return [
            'code' => $code,
            'severity' => $severity,
            'component_type' => $componentType,
            'message_en' => $messageEn,
            'message_ar' => $messageAr,
            'message' => $locale === 'ar' ? $messageAr : $messageEn,
            'suggested_fix_en' => $fixEn,
            'suggested_fix_ar' => $fixAr,
            'suggested_fix' => $locale === 'ar' ? $fixAr : $fixEn,
            'meta' => $meta,
        ];
    }
}

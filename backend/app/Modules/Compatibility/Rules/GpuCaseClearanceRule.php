<?php

namespace App\Modules\Compatibility\Rules;

class GpuCaseClearanceRule implements CompatibilityRuleInterface
{
    private const TIGHT_CLEARANCE_MM = 10;

    public function evaluate(array $components): ?CompatibilityCheckResult
    {
        $gpu = $components['gpu'] ?? null;
        $case = $components['case'] ?? null;

        if ($gpu === null || $case === null) {
            return null;
        }

        $involved = [(int) $gpu->id, (int) $case->id];
        $gpuLength = $gpu->gpuSpec?->length_mm;
        $maxGpuLength = $case->caseSpec?->max_gpu_length_mm;

        if ($gpuLength === null || $maxGpuLength === null) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_UNKNOWN,
                code: 'gpu_case_clearance_unknown',
                messageEn: 'Cannot verify GPU length clearance because GPU length or case max GPU length is missing.',
                messageAr: 'تعذر التحقق من طول كرت الشاشة ومساحة الصندوق بسبب نقص بيانات الأبعاد.',
                involvedComponents: $involved,
            );
        }

        if ($gpuLength > $maxGpuLength) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_ERROR,
                code: 'gpu_case_length_exceeded',
                messageEn: "GPU length ({$gpuLength} mm) exceeds case maximum GPU clearance ({$maxGpuLength} mm).",
                messageAr: "طول كرت الشاشة ({$gpuLength} مم) يتجاوز الحد الأقصى للصندوق ({$maxGpuLength} مم).",
                involvedComponents: $involved,
            );
        }

        $margin = $maxGpuLength - $gpuLength;
        if ($margin <= self::TIGHT_CLEARANCE_MM) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_WARNING,
                code: 'gpu_case_tight_clearance',
                messageEn: "GPU fits with tight clearance ({$margin} mm remaining; {$gpuLength} mm / {$maxGpuLength} mm).",
                messageAr: "كرت الشاشة يتسع بمساحة ضيقة (متبقي {$margin} مم؛ {$gpuLength} مم / {$maxGpuLength} مم).",
                involvedComponents: $involved,
            );
        }

        return new CompatibilityCheckResult(
            status: CompatibilityCheckResult::STATUS_OK,
            code: 'gpu_case_clearance_ok',
            messageEn: "GPU length ({$gpuLength} mm) fits comfortably inside case ({$maxGpuLength} mm max).",
            messageAr: "طول كرت الشاشة ({$gpuLength} مم) مناسب لمساحة الصندوق ({$maxGpuLength} مم كحد أقصى).",
            involvedComponents: $involved,
        );
    }
}

<?php

namespace App\Modules\Compatibility\Rules;

use App\Modules\Compatibility\Scopes\CompatibilityQueryFilter;

class PsuWattageHeadroomRule implements CompatibilityRuleInterface
{
    private const HEADROOM_MULTIPLIER = 1.25;

    public function evaluate(array $components): ?CompatibilityCheckResult
    {
        $psu = $components['psu'] ?? null;
        $cpu = $components['cpu'] ?? null;
        $gpu = $components['gpu'] ?? null;

        if ($psu === null || ($cpu === null && $gpu === null)) {
            return null;
        }

        $involved = [(int) $psu->id];
        if ($cpu !== null) {
            $involved[] = (int) $cpu->id;
        }
        if ($gpu !== null) {
            $involved[] = (int) $gpu->id;
        }

        $psuWattage = $psu->psuSpec?->wattage;
        if ($psuWattage === null) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_UNKNOWN,
                code: 'psu_wattage_unknown',
                messageEn: 'Cannot verify PSU wattage headroom because PSU wattage specification is missing.',
                messageAr: 'تعذر التحقق من قدرة مزود الطاقة بسبب نقص بيانات الواط.',
                involvedComponents: $involved,
            );
        }

        if ($cpu !== null && $cpu->cpuSpec?->tdp_w === null) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_UNKNOWN,
                code: 'psu_wattage_unknown',
                messageEn: 'Cannot verify PSU wattage headroom because CPU TDP specification is missing.',
                messageAr: 'تعذر التحقق من قدرة مزود الطاقة بسبب نقص بيانات استهلاك المعالج.',
                involvedComponents: $involved,
            );
        }

        $gpuNeedsTdp = $gpu !== null && ! ($gpu->gpuSpec?->is_integrated ?? false);
        if ($gpuNeedsTdp && $gpu->gpuSpec?->tdp_w === null) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_UNKNOWN,
                code: 'psu_wattage_unknown',
                messageEn: 'Cannot verify PSU wattage headroom because GPU TDP specification is missing.',
                messageAr: 'تعذر التحقق من قدرة مزود الطاقة بسبب نقص بيانات استهلاك كرت الشاشة.',
                involvedComponents: $involved,
            );
        }

        $cpuTdp = $cpu?->cpuSpec?->tdp_w ?? 0;
        $gpuTdp = $gpu?->gpuSpec?->tdp_w ?? 0;
        $estimatedWattage = $cpuTdp + $gpuTdp + CompatibilityQueryFilter::SYSTEM_BASE_OVERHEAD_W;
        $recommendedWattage = (int) ceil($estimatedWattage * self::HEADROOM_MULTIPLIER);

        if ($psuWattage < $estimatedWattage) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_ERROR,
                code: 'psu_wattage_insufficient',
                messageEn: "PSU wattage ({$psuWattage} W) is below estimated system power draw ({$estimatedWattage} W).",
                messageAr: "قدرة مزود الطاقة ({$psuWattage} واط) أقل من الاستهلاك المقدر للنظام ({$estimatedWattage} واط).",
                involvedComponents: $involved,
            );
        }

        if ($psuWattage < $recommendedWattage) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_WARNING,
                code: 'psu_wattage_low_headroom',
                messageEn: "PSU wattage ({$psuWattage} W) meets draw ({$estimatedWattage} W) but is below recommended {$recommendedWattage} W headroom.",
                messageAr: "قدرة مزود الطاقة ({$psuWattage} واط) تغطي الاستهلاك ({$estimatedWattage} واط) لكنها أقل من الموصى به ({$recommendedWattage} واط).",
                involvedComponents: $involved,
            );
        }

        return new CompatibilityCheckResult(
            status: CompatibilityCheckResult::STATUS_OK,
            code: 'psu_wattage_sufficient',
            messageEn: "PSU wattage ({$psuWattage} W) provides sufficient headroom for estimated {$estimatedWattage} W draw.",
            messageAr: "قدرة مزود الطاقة ({$psuWattage} واط) توفر هامش أمان كافياً للاستهلاك المقدر ({$estimatedWattage} واط).",
            involvedComponents: $involved,
        );
    }
}

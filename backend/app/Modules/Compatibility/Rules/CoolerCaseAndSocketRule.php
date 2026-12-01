<?php

namespace App\Modules\Compatibility\Rules;

class CoolerCaseAndSocketRule implements CompatibilityRuleInterface
{
    private const TIGHT_HEIGHT_CLEARANCE_MM = 5;

    public function evaluate(array $components): ?CompatibilityCheckResult
    {
        $cooler = $components['cooler'] ?? null;
        $cpu = $components['cpu'] ?? null;
        $case = $components['case'] ?? null;

        if ($cooler === null || ($cpu === null && $case === null)) {
            return null;
        }

        $coolerSpec = $cooler->coolerSpec;
        $involved = [(int) $cooler->id];
        if ($cpu !== null) {
            $involved[] = (int) $cpu->id;
        }
        if ($case !== null) {
            $involved[] = (int) $case->id;
        }

        $hasUnknown = false;
        $unknownResult = null;
        $warningResult = null;

        // 1. Check CPU socket support
        if ($cpu !== null) {
            $cpuSocket = trim((string) ($cpu->cpuSpec?->socket ?? ''));
            $socketSupportRaw = trim((string) ($coolerSpec?->socket_support ?? ''));

            if ($cpuSocket === '' || $socketSupportRaw === '') {
                $hasUnknown = true;
                $unknownResult = new CompatibilityCheckResult(
                    status: CompatibilityCheckResult::STATUS_UNKNOWN,
                    code: 'cooler_cpu_socket_unknown',
                    messageEn: 'Cannot verify cooler CPU socket support because socket specification is missing.',
                    messageAr: 'تعذر التحقق من دعم المبرد لمقبس المعالج بسبب نقص بيانات المقبس.',
                    involvedComponents: $involved,
                );
            } else {
                $supportedSockets = array_values(array_filter(array_map(
                    static fn (string $v): string => strtoupper(str_replace(' ', '', trim($v))),
                    explode(',', $socketSupportRaw)
                )));

                if (! in_array(strtoupper(str_replace(' ', '', $cpuSocket)), $supportedSockets, true)) {
                    return new CompatibilityCheckResult(
                        status: CompatibilityCheckResult::STATUS_ERROR,
                        code: 'cooler_cpu_socket_unsupported',
                        messageEn: "Cooler does not support CPU socket {$cpuSocket} (supported: {$socketSupportRaw}).",
                        messageAr: "المبرد لا يدعم مقبس المعالج {$cpuSocket} (المقاسات المدعومة: {$socketSupportRaw}).",
                        involvedComponents: $involved,
                    );
                }
            }

            if ($cpu->cpuSpec?->tdp_w !== null && $coolerSpec?->tdp_rating_w !== null && $cpu->cpuSpec->tdp_w > $coolerSpec->tdp_rating_w) {
                $warningResult = new CompatibilityCheckResult(
                    status: CompatibilityCheckResult::STATUS_WARNING,
                    code: 'cooler_tdp_insufficient',
                    messageEn: "CPU TDP ({$cpu->cpuSpec->tdp_w} W) exceeds cooler rated TDP ({$coolerSpec->tdp_rating_w} W).",
                    messageAr: "استهلاك المعالج الحراري ({$cpu->cpuSpec->tdp_w} واط) يتجاوز قدرة المبرد ({$coolerSpec->tdp_rating_w} واط).",
                    involvedComponents: $involved,
                );
            }
        }

        // 2. Check Case cooler height clearance
        if ($case !== null) {
            $coolerHeight = $coolerSpec?->height_mm;
            $maxCoolerHeight = $case->caseSpec?->max_cooler_height_mm;

            if ($coolerHeight === null || $maxCoolerHeight === null) {
                if (! $hasUnknown) {
                    $hasUnknown = true;
                    $unknownResult = new CompatibilityCheckResult(
                        status: CompatibilityCheckResult::STATUS_UNKNOWN,
                        code: 'cooler_case_clearance_unknown',
                        messageEn: 'Cannot verify cooler height clearance because cooler height or case max cooler height is missing.',
                        messageAr: 'تعذر التحقق من ارتفاع المبرد ومساحة الصندوق بسبب نقص بيانات الأبعاد.',
                        involvedComponents: $involved,
                    );
                }
            } elseif ($coolerHeight > $maxCoolerHeight) {
                return new CompatibilityCheckResult(
                    status: CompatibilityCheckResult::STATUS_ERROR,
                    code: 'cooler_case_height_exceeded',
                    messageEn: "Cooler height ({$coolerHeight} mm) exceeds case maximum cooler clearance ({$maxCoolerHeight} mm).",
                    messageAr: "ارتفاع المبرد ({$coolerHeight} مم) يتجاوز الحد الأقصى للصندوق ({$maxCoolerHeight} مم).",
                    involvedComponents: $involved,
                );
            } elseif (($maxCoolerHeight - $coolerHeight) <= self::TIGHT_HEIGHT_CLEARANCE_MM) {
                $margin = $maxCoolerHeight - $coolerHeight;
                $warningResult ??= new CompatibilityCheckResult(
                    status: CompatibilityCheckResult::STATUS_WARNING,
                    code: 'cooler_case_tight_clearance',
                    messageEn: "Cooler fits with tight height clearance ({$margin} mm remaining).",
                    messageAr: "المبرد يتسع بارتفاع ضيق (متبقي {$margin} مم).",
                    involvedComponents: $involved,
                );
            }
        }

        if ($hasUnknown && $unknownResult !== null) {
            return $unknownResult;
        }

        if ($warningResult !== null) {
            return $warningResult;
        }

        return new CompatibilityCheckResult(
            status: CompatibilityCheckResult::STATUS_OK,
            code: 'cooler_compatible',
            messageEn: 'CPU cooler is compatible with the selected CPU and case.',
            messageAr: 'مبرد المعالج متوافق مع المعالج والصندوق المختارين.',
            involvedComponents: $involved,
        );
    }
}

<?php

namespace App\Modules\Compatibility\Rules;

class CpuRamSupportRule implements CompatibilityRuleInterface
{
    public function evaluate(array $components): ?CompatibilityCheckResult
    {
        $cpu = $components['cpu'] ?? null;
        $ram = $components['ram'] ?? null;

        if ($cpu === null || $ram === null) {
            return null;
        }

        $involved = [(int) $cpu->id, (int) $ram->id];
        $cpuSpec = $cpu->cpuSpec;
        $ramSpec = $ram->ramSpec;

        $cpuMemoryTypesRaw = trim((string) ($cpuSpec?->memory_types ?? ''));
        $ramType = trim((string) ($ramSpec?->type ?? ''));

        if ($cpuMemoryTypesRaw === '' || $ramType === '') {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_UNKNOWN,
                code: 'cpu_ram_support_unknown',
                messageEn: 'Cannot verify CPU memory support because CPU memory_types or RAM type specification is missing.',
                messageAr: 'تعذر التحقق من دعم المعالج للذاكرة بسبب نقص مواصفات نوع الذاكرة.',
                involvedComponents: $involved,
            );
        }

        $supportedTypes = array_values(array_filter(array_map(
            static fn (string $v): string => strtoupper(trim($v)),
            explode(',', $cpuMemoryTypesRaw)
        )));

        if (! in_array(strtoupper($ramType), $supportedTypes, true)) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_ERROR,
                code: 'cpu_ram_type_unsupported',
                messageEn: "CPU does not support {$ramType} memory (supported: {$cpuMemoryTypesRaw}).",
                messageAr: "المعالج لا يدعم ذاكرة {$ramType} (المدعوم: {$cpuMemoryTypesRaw}).",
                involvedComponents: $involved,
            );
        }

        if ($cpuSpec->max_memory_gb !== null && $ramSpec->capacity_gb !== null && $ramSpec->capacity_gb > $cpuSpec->max_memory_gb) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_ERROR,
                code: 'cpu_ram_capacity_exceeded',
                messageEn: "RAM capacity ({$ramSpec->capacity_gb} GB) exceeds CPU maximum memory support ({$cpuSpec->max_memory_gb} GB).",
                messageAr: "سعة الذاكرة ({$ramSpec->capacity_gb} جيجابايت) تتجاوز الحد الأقصى المدعوم من المعالج ({$cpuSpec->max_memory_gb} جيجابايت).",
                involvedComponents: $involved,
            );
        }

        if ($cpuSpec->max_memory_speed_mts !== null && $ramSpec->speed_mts !== null && $ramSpec->speed_mts > $cpuSpec->max_memory_speed_mts) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_WARNING,
                code: 'cpu_ram_speed_exceeds_rated',
                messageEn: "RAM speed ({$ramSpec->speed_mts} MT/s) exceeds CPU JEDEC rated speed ({$cpuSpec->max_memory_speed_mts} MT/s); XMP/EXPO profile required.",
                messageAr: "سرعة الذاكرة ({$ramSpec->speed_mts} MT/s) تتجاوز السرعة القياسية للمعالج ({$cpuSpec->max_memory_speed_mts} MT/s) وقد تتطلب تفعيل XMP/EXPO.",
                involvedComponents: $involved,
            );
        }

        return new CompatibilityCheckResult(
            status: CompatibilityCheckResult::STATUS_OK,
            code: 'cpu_ram_compatible',
            messageEn: "CPU natively supports {$ramType} memory.",
            messageAr: "المعالج يدعم ذاكرة {$ramType} بشكل متوافق.",
            involvedComponents: $involved,
        );
    }
}

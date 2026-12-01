<?php

namespace App\Modules\Compatibility\Rules;

class RamMotherboardTypeAndCapacityRule implements CompatibilityRuleInterface
{
    public function evaluate(array $components): ?CompatibilityCheckResult
    {
        $ram = $components['ram'] ?? null;
        $motherboard = $components['motherboard'] ?? null;

        if ($ram === null || $motherboard === null) {
            return null;
        }

        $involved = [(int) $ram->id, (int) $motherboard->id];
        $ramSpec = $ram->ramSpec;
        $moboSpec = $motherboard->motherboardSpec;

        $ramType = trim((string) ($ramSpec?->type ?? ''));
        $moboMemType = trim((string) ($moboSpec?->memory_type ?? ''));

        if ($ramType === '' || $moboMemType === '') {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_UNKNOWN,
                code: 'ram_motherboard_spec_unknown',
                messageEn: 'Cannot verify RAM and motherboard compatibility because memory type specification is missing.',
                messageAr: 'تعذر التحقق من توافق الذاكرة العشوائية واللوحة الأم بسبب نقص نوع الذاكرة.',
                involvedComponents: $involved,
            );
        }

        if (strtoupper($ramType) !== strtoupper($moboMemType)) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_ERROR,
                code: 'ram_motherboard_type_mismatch',
                messageEn: "RAM type {$ramType} is incompatible with motherboard memory type {$moboMemType}.",
                messageAr: "نوع الذاكرة {$ramType} غير متوافق مع اللوحة الأم التي تدعم {$moboMemType}.",
                involvedComponents: $involved,
            );
        }

        if ($ramSpec?->form_factor !== null && strtoupper($ramSpec->form_factor) === 'SODIMM') {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_ERROR,
                code: 'ram_motherboard_form_factor_mismatch',
                messageEn: 'SODIMM laptop memory modules are incompatible with standard desktop DIMM motherboard slots.',
                messageAr: 'ذاكرة SODIMM المخصصة للحواسيب المحمولة غير متوافقة مع منافذ DIMM في اللوحة الأم المكتبية.',
                involvedComponents: $involved,
            );
        }

        if ($ramSpec?->modules !== null && $moboSpec?->memory_slots !== null && $ramSpec->modules > $moboSpec->memory_slots) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_ERROR,
                code: 'ram_motherboard_slots_exceeded',
                messageEn: "RAM kit requires {$ramSpec->modules} slots, but motherboard only has {$moboSpec->memory_slots} DIMM slots.",
                messageAr: "طقم الذاكرة يتطلب {$ramSpec->modules} منافذ، بينما اللوحة الأم تحتوي على {$moboSpec->memory_slots} فقط.",
                involvedComponents: $involved,
            );
        }

        if ($ramSpec?->capacity_gb === null || $moboSpec?->max_memory_gb === null) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_UNKNOWN,
                code: 'ram_motherboard_capacity_unknown',
                messageEn: 'Cannot verify RAM capacity limit because capacity or motherboard max memory specification is missing.',
                messageAr: 'تعذر التحقق من سعة الذاكرة القصوى بسبب نقص بيانات السعة في الذاكرة أو اللوحة الأم.',
                involvedComponents: $involved,
            );
        }

        if ($ramSpec->capacity_gb > $moboSpec->max_memory_gb) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_ERROR,
                code: 'ram_motherboard_capacity_exceeded',
                messageEn: "RAM capacity ({$ramSpec->capacity_gb} GB) exceeds motherboard maximum ({$moboSpec->max_memory_gb} GB).",
                messageAr: "سعة الذاكرة ({$ramSpec->capacity_gb} جيجابايت) تتجاوز الحد الأقصى للوحة الأم ({$moboSpec->max_memory_gb} جيجابايت).",
                involvedComponents: $involved,
            );
        }

        if ($ramSpec->speed_mts !== null && $moboSpec->max_memory_speed !== null && $ramSpec->speed_mts > $moboSpec->max_memory_speed) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_WARNING,
                code: 'ram_motherboard_speed_downclock',
                messageEn: "RAM speed ({$ramSpec->speed_mts} MT/s) exceeds motherboard rated max ({$moboSpec->max_memory_speed} MT/s) and may downclock.",
                messageAr: "سرعة الذاكرة ({$ramSpec->speed_mts} MT/s) تتجاوز الحد المدعوم للوحة الأم ({$moboSpec->max_memory_speed} MT/s) وقد تعمل بتردد أقل.",
                involvedComponents: $involved,
            );
        }

        return new CompatibilityCheckResult(
            status: CompatibilityCheckResult::STATUS_OK,
            code: 'ram_motherboard_compatible',
            messageEn: "RAM ({$ramSpec->capacity_gb} GB {$ramType}) is compatible with the motherboard.",
            messageAr: "الذاكرة ({$ramSpec->capacity_gb} جيجابايت {$ramType}) متوافقة مع اللوحة الأم.",
            involvedComponents: $involved,
        );
    }
}

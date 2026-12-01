<?php

namespace App\Modules\Compatibility\Rules;

class CaseMotherboardFormFactorRule implements CompatibilityRuleInterface
{
    public function evaluate(array $components): ?CompatibilityCheckResult
    {
        $case = $components['case'] ?? null;
        $motherboard = $components['motherboard'] ?? null;

        if ($case === null || $motherboard === null) {
            return null;
        }

        $involved = [(int) $case->id, (int) $motherboard->id];
        $supportedRaw = trim((string) ($case->caseSpec?->form_factors_supported ?? ''));
        $moboFormFactor = trim((string) ($motherboard->motherboardSpec?->form_factor ?? ''));

        if ($supportedRaw === '' || $moboFormFactor === '') {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_UNKNOWN,
                code: 'case_motherboard_form_factor_unknown',
                messageEn: 'Cannot verify case and motherboard form factor compatibility because specification is missing.',
                messageAr: 'تعذر التحقق من توافق حجم الصندوق واللوحة الأم بسبب نقص بيانات عامل الشكل.',
                involvedComponents: $involved,
            );
        }

        $supported = array_values(array_filter(array_map(
            static fn (string $v): string => strtoupper(str_replace(' ', '', trim($v))),
            explode(',', $supportedRaw)
        )));

        $normalizedMobo = strtoupper(str_replace(' ', '', $moboFormFactor));

        if (! in_array($normalizedMobo, $supported, true)) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_ERROR,
                code: 'case_motherboard_form_factor_mismatch',
                messageEn: "Case does not support {$moboFormFactor} motherboards (supported: {$supportedRaw}).",
                messageAr: "الصندوق لا يدعم اللوحات الأم بمقاس {$moboFormFactor} (المقاسات المدعومة: {$supportedRaw}).",
                involvedComponents: $involved,
            );
        }

        return new CompatibilityCheckResult(
            status: CompatibilityCheckResult::STATUS_OK,
            code: 'case_motherboard_form_factor_match',
            messageEn: "Case supports {$moboFormFactor} motherboard form factor.",
            messageAr: "الصندوق يدعم مقاس اللوحة الأم {$moboFormFactor}.",
            involvedComponents: $involved,
        );
    }
}

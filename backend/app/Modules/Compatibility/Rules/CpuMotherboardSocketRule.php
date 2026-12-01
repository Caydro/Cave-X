<?php

namespace App\Modules\Compatibility\Rules;

class CpuMotherboardSocketRule implements CompatibilityRuleInterface
{
    public function evaluate(array $components): ?CompatibilityCheckResult
    {
        $cpu = $components['cpu'] ?? null;
        $motherboard = $components['motherboard'] ?? null;

        if ($cpu === null || $motherboard === null) {
            return null;
        }

        $involved = [(int) $cpu->id, (int) $motherboard->id];
        $cpuSocket = trim((string) ($cpu->cpuSpec?->socket ?? ''));
        $moboSocket = trim((string) ($motherboard->motherboardSpec?->socket ?? ''));

        if ($cpuSocket === '' || $moboSocket === '') {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_UNKNOWN,
                code: 'cpu_motherboard_socket_unknown',
                messageEn: 'Cannot verify CPU and motherboard socket compatibility because socket specification is missing.',
                messageAr: 'تعذر التحقق من توافق مقبس المعالج واللوحة الأم بسبب نقص بيانات المقبس.',
                involvedComponents: $involved,
            );
        }

        if (strtoupper($cpuSocket) !== strtoupper($moboSocket)) {
            return new CompatibilityCheckResult(
                status: CompatibilityCheckResult::STATUS_ERROR,
                code: 'cpu_motherboard_socket_mismatch',
                messageEn: "CPU socket {$cpuSocket} is incompatible with motherboard socket {$moboSocket}.",
                messageAr: "مقبس المعالج {$cpuSocket} غير متوافق مع مقبس اللوحة الأم {$moboSocket}.",
                involvedComponents: $involved,
            );
        }

        return new CompatibilityCheckResult(
            status: CompatibilityCheckResult::STATUS_OK,
            code: 'cpu_motherboard_socket_match',
            messageEn: "CPU and motherboard share the {$cpuSocket} socket.",
            messageAr: "المعالج واللوحة الأم متوافقان على مقبس {$cpuSocket}.",
            involvedComponents: $involved,
        );
    }
}

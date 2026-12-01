<?php

namespace App\Modules\Compatibility\Rules;

use App\Modules\HardwareCatalog\Models\HardwareComponent;

interface CompatibilityRuleInterface
{
    /**
     * Evaluate compatibility for the given build components keyed by type code.
     * Returns null when the rule is not applicable because required slots are absent.
     *
     * @param  array<string, HardwareComponent>  $components
     */
    public function evaluate(array $components): ?CompatibilityCheckResult;
}

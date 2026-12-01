<?php

namespace App\Modules\Compatibility;

use App\Modules\Compatibility\Rules\CaseMotherboardFormFactorRule;
use App\Modules\Compatibility\Rules\CompatibilityCheckResult;
use App\Modules\Compatibility\Rules\CompatibilityRuleInterface;
use App\Modules\Compatibility\Rules\CoolerCaseAndSocketRule;
use App\Modules\Compatibility\Rules\CpuMotherboardSocketRule;
use App\Modules\Compatibility\Rules\CpuRamSupportRule;
use App\Modules\Compatibility\Rules\GpuCaseClearanceRule;
use App\Modules\Compatibility\Rules\PsuWattageHeadroomRule;
use App\Modules\Compatibility\Rules\RamMotherboardTypeAndCapacityRule;
use App\Modules\Compatibility\Scopes\CompatibilityQueryFilter;
use App\Modules\HardwareCatalog\Models\HardwareComponent;

class CompatibilityCheckerService
{
    /** @var array<int, CompatibilityRuleInterface> */
    private array $rules;

    /**
     * @param  array<int, CompatibilityRuleInterface>|null  $rules
     */
    public function __construct(?array $rules = null)
    {
        $this->rules = $rules ?? [
            new CpuMotherboardSocketRule,
            new RamMotherboardTypeAndCapacityRule,
            new CpuRamSupportRule,
            new CaseMotherboardFormFactorRule,
            new GpuCaseClearanceRule,
            new CoolerCaseAndSocketRule,
            new PsuWattageHeadroomRule,
        ];
    }

    /**
     * Evaluate all compatibility rules for the given component IDs.
     *
     * @param  array<int, int>  $componentIds
     * @return array{
     *     overall_status: string,
     *     is_compatible: bool,
     *     estimated_wattage: int,
     *     recommended_psu_wattage: int,
     *     summary: array{ok: int, warning: int, error: int, unknown: int},
     *     checks: array<int, array{status: string, code: string, message_en: string, message_ar: string, involved_components: array<int, int>}>
     * }
     */
    public function check(array $componentIds): array
    {
        $ids = array_values(array_unique(array_filter(array_map('intval', $componentIds), fn (int $id): bool => $id > 0)));
        $byType = $this->loadComponentsByType($ids);

        $checks = [];
        $summary = [
            CompatibilityCheckResult::STATUS_OK => 0,
            CompatibilityCheckResult::STATUS_WARNING => 0,
            CompatibilityCheckResult::STATUS_ERROR => 0,
            CompatibilityCheckResult::STATUS_UNKNOWN => 0,
        ];

        foreach ($this->rules as $rule) {
            $result = $rule->evaluate($byType);
            if ($result === null) {
                continue;
            }

            $summary[$result->status] = ($summary[$result->status] ?? 0) + 1;
            $checks[] = $result->toArray();
        }

        $overallStatus = $this->resolveOverallStatus($summary);

        $cpuTdp = ($byType['cpu'] ?? null)?->cpuSpec?->tdp_w;
        $gpuTdp = ($byType['gpu'] ?? null)?->gpuSpec?->tdp_w;
        $hasPowerDraw = $cpuTdp !== null || $gpuTdp !== null;
        $estimatedWattage = $hasPowerDraw
            ? (($cpuTdp ?? 0) + ($gpuTdp ?? 0) + CompatibilityQueryFilter::SYSTEM_BASE_OVERHEAD_W)
            : 0;
        $recommendedPsuWattage = $estimatedWattage > 0
            ? (int) ceil($estimatedWattage * 1.25)
            : 0;

        return [
            'overall_status' => $overallStatus,
            'is_compatible' => $summary[CompatibilityCheckResult::STATUS_ERROR] === 0,
            'estimated_wattage' => $estimatedWattage,
            'recommended_psu_wattage' => $recommendedPsuWattage,
            'summary' => $summary,
            'checks' => $checks,
        ];
    }

    /**
     * @param  array<int, int>  $ids
     * @return array<string, HardwareComponent>
     */
    private function loadComponentsByType(array $ids): array
    {
        if ($ids === []) {
            return [];
        }

        $components = HardwareComponent::query()
            ->with([
                'type:id,code',
                'cpuSpec',
                'gpuSpec',
                'motherboardSpec',
                'ramSpec',
                'storageSpec',
                'psuSpec',
                'caseSpec',
                'coolerSpec',
            ])
            ->whereIn('id', $ids)
            ->get();

        $byType = [];
        foreach ($components as $component) {
            $code = $component->resolveTypeCode();
            if ($code !== null && ! isset($byType[$code])) {
                $byType[$code] = $component;
            }
        }

        return $byType;
    }

    /**
     * @param  array{ok: int, warning: int, error: int, unknown: int}  $summary
     */
    private function resolveOverallStatus(array $summary): string
    {
        if ($summary[CompatibilityCheckResult::STATUS_ERROR] > 0) {
            return CompatibilityCheckResult::STATUS_ERROR;
        }

        if ($summary[CompatibilityCheckResult::STATUS_UNKNOWN] > 0) {
            return CompatibilityCheckResult::STATUS_UNKNOWN;
        }

        if ($summary[CompatibilityCheckResult::STATUS_WARNING] > 0) {
            return CompatibilityCheckResult::STATUS_WARNING;
        }

        return CompatibilityCheckResult::STATUS_OK;
    }
}

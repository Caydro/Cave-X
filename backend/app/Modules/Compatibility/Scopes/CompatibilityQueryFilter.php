<?php

namespace App\Modules\Compatibility\Scopes;

use App\Modules\HardwareCatalog\Models\CaseSpec;
use App\Modules\HardwareCatalog\Models\CoolerSpec;
use App\Modules\HardwareCatalog\Models\CpuSpec;
use App\Modules\HardwareCatalog\Models\GpuSpec;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\MotherboardSpec;
use App\Modules\HardwareCatalog\Models\PsuSpec;
use App\Modules\HardwareCatalog\Models\RamSpec;
use Illuminate\Database\Eloquent\Builder;

class CompatibilityQueryFilter
{
    public const SYSTEM_BASE_OVERHEAD_W = 70;

    /**
     * Parse raw ?compatible_with[] query parameter (supports arrays and comma-separated values).
     *
     * @return array<int, int>
     */
    public static function parseIds(mixed $raw): array
    {
        if ($raw === null || $raw === '' || $raw === []) {
            return [];
        }

        $items = is_array($raw) ? $raw : [$raw];
        $ids = [];

        foreach ($items as $item) {
            foreach (explode(',', (string) $item) as $part) {
                $id = (int) trim($part);
                if ($id > 0) {
                    $ids[] = $id;
                }
            }
        }

        return array_values(array_unique($ids));
    }

    /**
     * Apply native SQL WHERE filters on the candidate's typed spec table
     * based on the selected reference component IDs.
     *
     * @param  Builder<HardwareComponent>  $query
     * @param  array<int, int>  $compatibleWithIds
     */
    public function apply(Builder $query, string $candidateTypeCode, array $compatibleWithIds): void
    {
        $ids = array_values(array_unique(array_filter(array_map('intval', $compatibleWithIds), fn (int $id): bool => $id > 0)));
        if ($ids === []) {
            return;
        }

        $specClass = HardwareComponent::TYPE_SPEC_CLASSES[$candidateTypeCode] ?? null;
        if ($specClass === null) {
            return;
        }

        $selected = $this->loadSelectedByType($ids);
        if ($selected === []) {
            return;
        }

        $specTable = (new $specClass)->getTable();
        $this->ensureJoined($query, $specTable);

        match ($candidateTypeCode) {
            'cpu' => $this->filterCpuCandidates($query, $specTable, $selected),
            'motherboard' => $this->filterMotherboardCandidates($query, $specTable, $selected),
            'ram' => $this->filterRamCandidates($query, $specTable, $selected),
            'case' => $this->filterCaseCandidates($query, $specTable, $selected),
            'gpu' => $this->filterGpuCandidates($query, $specTable, $selected),
            'cooler' => $this->filterCoolerCandidates($query, $specTable, $selected),
            'psu' => $this->filterPsuCandidates($query, $specTable, $selected),
            default => null,
        };
    }

    /**
     * Load only the selected reference components (1..N selected IDs), never candidates.
     *
     * @param  array<int, int>  $ids
     * @return array<string, HardwareComponent>
     */
    private function loadSelectedByType(array $ids): array
    {
        $components = HardwareComponent::query()
            ->with([
                'type:id,code',
                'cpuSpec',
                'gpuSpec',
                'motherboardSpec',
                'ramSpec',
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
     * @param  Builder<HardwareComponent>  $query
     */
    private function ensureJoined(Builder $query, string $specTable): void
    {
        $joins = $query->getQuery()->joins ?? [];
        foreach ($joins as $join) {
            if ($join->table === $specTable) {
                return;
            }
        }

        $query->join($specTable, "{$specTable}.component_id", '=', 'hardware_components.id');
    }

    /**
     * @param  Builder<HardwareComponent>  $query
     * @param  array<string, HardwareComponent>  $selected
     */
    private function filterCpuCandidates(Builder $query, string $table, array $selected): void
    {
        /** @var MotherboardSpec|null $mobo */
        $mobo = ($selected['motherboard'] ?? null)?->motherboardSpec;
        if ($mobo !== null && $this->hasText($mobo->socket)) {
            $query->where("{$table}.socket", '=', trim((string) $mobo->socket));
        }

        /** @var RamSpec|null $ram */
        $ram = ($selected['ram'] ?? null)?->ramSpec;
        if ($ram !== null && $this->hasText($ram->type)) {
            $this->whereCsvContains($query, "{$table}.memory_types", (string) $ram->type);
        }

        /** @var CoolerSpec|null $cooler */
        $cooler = ($selected['cooler'] ?? null)?->coolerSpec;
        if ($cooler !== null && $this->hasText($cooler->socket_support)) {
            $sockets = $this->parseCsv((string) $cooler->socket_support);
            if ($sockets !== []) {
                $query->whereIn("{$table}.socket", $sockets);
            }
        }

        /** @var PsuSpec|null $psu */
        $psu = ($selected['psu'] ?? null)?->psuSpec;
        if ($psu !== null && $psu->wattage !== null) {
            $gpuTdp = ($selected['gpu'] ?? null)?->gpuSpec?->tdp_w ?? 0;
            $maxCpuTdp = $psu->wattage - $gpuTdp - self::SYSTEM_BASE_OVERHEAD_W;
            if ($maxCpuTdp < 0) {
                $query->whereRaw('1 = 0');
            } else {
                $query->where("{$table}.tdp_w", '<=', $maxCpuTdp);
            }
        }
    }

    /**
     * @param  Builder<HardwareComponent>  $query
     * @param  array<string, HardwareComponent>  $selected
     */
    private function filterMotherboardCandidates(Builder $query, string $table, array $selected): void
    {
        /** @var CpuSpec|null $cpu */
        $cpu = ($selected['cpu'] ?? null)?->cpuSpec;
        if ($cpu !== null && $this->hasText($cpu->socket)) {
            $query->where("{$table}.socket", '=', trim((string) $cpu->socket));
        }

        /** @var RamSpec|null $ram */
        $ram = ($selected['ram'] ?? null)?->ramSpec;
        if ($ram !== null) {
            if ($this->hasText($ram->type)) {
                $query->where("{$table}.memory_type", '=', trim((string) $ram->type));
            }
            if ($ram->capacity_gb !== null) {
                $query->where("{$table}.max_memory_gb", '>=', $ram->capacity_gb);
            }
        }

        /** @var CaseSpec|null $case */
        $case = ($selected['case'] ?? null)?->caseSpec;
        if ($case !== null && $this->hasText($case->form_factors_supported)) {
            $formFactors = $this->parseCsv((string) $case->form_factors_supported);
            if ($formFactors !== []) {
                $query->whereIn("{$table}.form_factor", $formFactors);
            }
        }
    }

    /**
     * @param  Builder<HardwareComponent>  $query
     * @param  array<string, HardwareComponent>  $selected
     */
    private function filterRamCandidates(Builder $query, string $table, array $selected): void
    {
        /** @var MotherboardSpec|null $mobo */
        $mobo = ($selected['motherboard'] ?? null)?->motherboardSpec;
        if ($mobo !== null) {
            $query->where("{$table}.form_factor", '=', 'DIMM');

            if ($this->hasText($mobo->memory_type)) {
                $query->where("{$table}.type", '=', trim((string) $mobo->memory_type));
            }
            if ($mobo->max_memory_gb !== null) {
                $query->where("{$table}.capacity_gb", '<=', $mobo->max_memory_gb);
            }
        }

        /** @var CpuSpec|null $cpu */
        $cpu = ($selected['cpu'] ?? null)?->cpuSpec;
        if ($cpu !== null && $this->hasText($cpu->memory_types)) {
            $types = $this->parseCsv((string) $cpu->memory_types);
            if ($types !== []) {
                $query->whereIn("{$table}.type", $types);
            }
        }
    }

    /**
     * @param  Builder<HardwareComponent>  $query
     * @param  array<string, HardwareComponent>  $selected
     */
    private function filterCaseCandidates(Builder $query, string $table, array $selected): void
    {
        /** @var MotherboardSpec|null $mobo */
        $mobo = ($selected['motherboard'] ?? null)?->motherboardSpec;
        if ($mobo !== null && $this->hasText($mobo->form_factor)) {
            $this->whereCsvContains($query, "{$table}.form_factors_supported", (string) $mobo->form_factor);
        }

        /** @var GpuSpec|null $gpu */
        $gpu = ($selected['gpu'] ?? null)?->gpuSpec;
        if ($gpu !== null && $gpu->length_mm !== null) {
            $query->where("{$table}.max_gpu_length_mm", '>=', $gpu->length_mm);
        }

        /** @var CoolerSpec|null $cooler */
        $cooler = ($selected['cooler'] ?? null)?->coolerSpec;
        if ($cooler !== null && $cooler->height_mm !== null) {
            $query->where("{$table}.max_cooler_height_mm", '>=', $cooler->height_mm);
        }
    }

    /**
     * @param  Builder<HardwareComponent>  $query
     * @param  array<string, HardwareComponent>  $selected
     */
    private function filterGpuCandidates(Builder $query, string $table, array $selected): void
    {
        /** @var CaseSpec|null $case */
        $case = ($selected['case'] ?? null)?->caseSpec;
        if ($case !== null && $case->max_gpu_length_mm !== null) {
            $query->where("{$table}.length_mm", '<=', $case->max_gpu_length_mm);
        }

        /** @var PsuSpec|null $psu */
        $psu = ($selected['psu'] ?? null)?->psuSpec;
        if ($psu !== null && $psu->wattage !== null) {
            $cpuTdp = ($selected['cpu'] ?? null)?->cpuSpec?->tdp_w ?? 0;
            $maxGpuTdp = $psu->wattage - $cpuTdp - self::SYSTEM_BASE_OVERHEAD_W;
            if ($maxGpuTdp < 0) {
                $query->whereRaw('1 = 0');
            } else {
                $query->where("{$table}.tdp_w", '<=', $maxGpuTdp);
            }
        }
    }

    /**
     * @param  Builder<HardwareComponent>  $query
     * @param  array<string, HardwareComponent>  $selected
     */
    private function filterCoolerCandidates(Builder $query, string $table, array $selected): void
    {
        /** @var CpuSpec|null $cpu */
        $cpu = ($selected['cpu'] ?? null)?->cpuSpec;
        if ($cpu !== null && $this->hasText($cpu->socket)) {
            $this->whereCsvContains($query, "{$table}.socket_support", (string) $cpu->socket);
        }

        /** @var CaseSpec|null $case */
        $case = ($selected['case'] ?? null)?->caseSpec;
        if ($case !== null && $case->max_cooler_height_mm !== null) {
            $maxHeight = $case->max_cooler_height_mm;
            $query->where(function (Builder $q) use ($table, $maxHeight): void {
                $q->where("{$table}.height_mm", '<=', $maxHeight)
                    ->orWhere(function (Builder $aio) use ($table): void {
                        $aio->where("{$table}.kind", '=', 'aio')
                            ->whereNull("{$table}.height_mm");
                    });
            });
        }
    }

    /**
     * @param  Builder<HardwareComponent>  $query
     * @param  array<string, HardwareComponent>  $selected
     */
    private function filterPsuCandidates(Builder $query, string $table, array $selected): void
    {
        $cpuTdp = ($selected['cpu'] ?? null)?->cpuSpec?->tdp_w;
        $gpuTdp = ($selected['gpu'] ?? null)?->gpuSpec?->tdp_w;

        if ($cpuTdp === null && $gpuTdp === null) {
            return;
        }

        $requiredWattage = ($cpuTdp ?? 0) + ($gpuTdp ?? 0) + self::SYSTEM_BASE_OVERHEAD_W;
        $query->where("{$table}.wattage", '>=', $requiredWattage);
    }

    /**
     * Native SQL filter checking whether a comma-separated column contains a token.
     *
     * @param  Builder<HardwareComponent>  $query
     */
    private function whereCsvContains(Builder $query, string $column, string $token): void
    {
        $normalizedToken = strtolower(str_replace(' ', '', trim($token)));
        $driver = $query->getConnection()->getDriverName();

        if ($driver === 'sqlite') {
            $query->whereRaw(
                "LOWER(',' || REPLACE({$column}, ' ', '') || ',') LIKE ?",
                ["%,{$normalizedToken},%"]
            );

            return;
        }

        $query->whereRaw(
            "FIND_IN_SET(?, LOWER(REPLACE({$column}, ' ', ''))) > 0",
            [$normalizedToken]
        );
    }

    /**
     * @return array<int, string>
     */
    private function parseCsv(string $value): array
    {
        $parts = array_map(static fn (string $v): string => trim($v), explode(',', $value));

        return array_values(array_filter($parts, static fn (string $v): bool => $v !== ''));
    }

    private function hasText(?string $value): bool
    {
        return $value !== null && trim($value) !== '';
    }
}

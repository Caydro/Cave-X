<?php

namespace App\Modules\HardwareCatalog\Models;

class CpuSpec extends TypedSpecModel
{
    protected $table = 'cpu_specs';

    protected $fillable = [
        'component_id',
        'manufacturer_id',
        'release_year',
        'socket',
        'cores',
        'performance_cores',
        'efficiency_cores',
        'threads',
        'base_clock_mhz',
        'boost_clock_mhz',
        'l3_cache_mb',
        'tdp_w',
        'max_turbo_power_w',
        'process_nm',
        'memory_types',
        'max_memory_gb',
        'max_memory_speed_mts',
        'pcie_version',
        'pcie_lanes',
        'has_igpu',
        'igpu_name',
        'is_mobile',
        'unlocked',
        'includes_cooler',
    ];

    protected function casts(): array
    {
        return [
            'component_id' => 'integer',
            'manufacturer_id' => 'integer',
            'release_year' => 'integer',
            'cores' => 'integer',
            'performance_cores' => 'integer',
            'efficiency_cores' => 'integer',
            'threads' => 'integer',
            'base_clock_mhz' => 'integer',
            'boost_clock_mhz' => 'integer',
            'l3_cache_mb' => 'float',
            'tdp_w' => 'integer',
            'max_turbo_power_w' => 'integer',
            'process_nm' => 'integer',
            'max_memory_gb' => 'integer',
            'max_memory_speed_mts' => 'integer',
            'pcie_version' => 'float',
            'pcie_lanes' => 'integer',
            'has_igpu' => 'boolean',
            'is_mobile' => 'boolean',
            'unlocked' => 'boolean',
            'includes_cooler' => 'boolean',
        ];
    }
}

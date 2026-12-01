<?php

namespace App\Modules\HardwareCatalog\Models;

class GpuSpec extends TypedSpecModel
{
    protected $table = 'gpu_specs';

    protected $fillable = [
        'component_id',
        'manufacturer_id',
        'release_year',
        'vram_gb',
        'vram_type',
        'memory_bus_bit',
        'memory_bandwidth_gbs',
        'shader_units',
        'rt_cores',
        'tensor_cores',
        'base_clock_mhz',
        'boost_clock_mhz',
        'tdp_w',
        'recommended_psu_w',
        'pcie_version',
        'pcie_lanes',
        'power_connectors',
        'length_mm',
        'slot_width',
        'is_mobile',
        'is_integrated',
        'video_encoders',
        'max_displays',
    ];

    protected function casts(): array
    {
        return [
            'component_id' => 'integer',
            'manufacturer_id' => 'integer',
            'release_year' => 'integer',
            'vram_gb' => 'float',
            'memory_bus_bit' => 'integer',
            'memory_bandwidth_gbs' => 'float',
            'shader_units' => 'integer',
            'rt_cores' => 'integer',
            'tensor_cores' => 'integer',
            'base_clock_mhz' => 'integer',
            'boost_clock_mhz' => 'integer',
            'tdp_w' => 'integer',
            'recommended_psu_w' => 'integer',
            'pcie_version' => 'float',
            'pcie_lanes' => 'integer',
            'length_mm' => 'integer',
            'slot_width' => 'float',
            'is_mobile' => 'boolean',
            'is_integrated' => 'boolean',
            'max_displays' => 'integer',
        ];
    }
}

<?php

namespace App\Modules\HardwareCatalog\Models;

class MotherboardSpec extends TypedSpecModel
{
    protected $table = 'motherboard_specs';

    protected $fillable = [
        'component_id',
        'manufacturer_id',
        'release_year',
        'socket',
        'chipset',
        'form_factor',
        'memory_type',
        'memory_slots',
        'max_memory_gb',
        'max_memory_speed',
        'm2_slots',
        'sata_ports',
        'pcie_x16_version',
        'pcie_x16_slots',
        'wifi',
        'vrm_quality_tier',
    ];

    protected function casts(): array
    {
        return [
            'component_id' => 'integer',
            'manufacturer_id' => 'integer',
            'release_year' => 'integer',
            'memory_slots' => 'integer',
            'max_memory_gb' => 'integer',
            'max_memory_speed' => 'integer',
            'm2_slots' => 'integer',
            'sata_ports' => 'integer',
            'pcie_x16_version' => 'float',
            'pcie_x16_slots' => 'integer',
            'vrm_quality_tier' => 'integer',
        ];
    }
}

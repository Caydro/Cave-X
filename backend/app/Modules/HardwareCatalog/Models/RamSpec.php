<?php

namespace App\Modules\HardwareCatalog\Models;

class RamSpec extends TypedSpecModel
{
    protected $table = 'ram_specs';

    protected $fillable = [
        'component_id',
        'manufacturer_id',
        'release_year',
        'type',
        'capacity_gb',
        'modules',
        'speed_mts',
        'cas_latency',
        'voltage',
        'form_factor',
        'ecc',
        'height_mm',
    ];

    protected function casts(): array
    {
        return [
            'component_id' => 'integer',
            'manufacturer_id' => 'integer',
            'release_year' => 'integer',
            'capacity_gb' => 'integer',
            'modules' => 'integer',
            'speed_mts' => 'integer',
            'cas_latency' => 'integer',
            'voltage' => 'float',
            'ecc' => 'boolean',
            'height_mm' => 'integer',
        ];
    }
}

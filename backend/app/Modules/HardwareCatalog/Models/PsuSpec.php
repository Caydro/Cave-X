<?php

namespace App\Modules\HardwareCatalog\Models;

class PsuSpec extends TypedSpecModel
{
    protected $table = 'psu_specs';

    protected $fillable = [
        'component_id',
        'manufacturer_id',
        'release_year',
        'wattage',
        'efficiency_rating',
        'modular',
        'form_factor',
        'pcie_connectors',
        'eps_connectors',
        'atx_version',
    ];

    protected function casts(): array
    {
        return [
            'component_id' => 'integer',
            'manufacturer_id' => 'integer',
            'release_year' => 'integer',
            'wattage' => 'integer',
            'pcie_connectors' => 'integer',
            'eps_connectors' => 'integer',
        ];
    }
}

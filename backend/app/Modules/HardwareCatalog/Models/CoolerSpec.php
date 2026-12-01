<?php

namespace App\Modules\HardwareCatalog\Models;

class CoolerSpec extends TypedSpecModel
{
    protected $table = 'cooler_specs';

    protected $fillable = [
        'component_id',
        'manufacturer_id',
        'release_year',
        'kind',
        'socket_support',
        'height_mm',
        'radiator_size_mm',
        'tdp_rating_w',
        'fan_size_mm',
    ];

    protected function casts(): array
    {
        return [
            'component_id' => 'integer',
            'manufacturer_id' => 'integer',
            'release_year' => 'integer',
            'height_mm' => 'integer',
            'radiator_size_mm' => 'integer',
            'tdp_rating_w' => 'integer',
            'fan_size_mm' => 'integer',
        ];
    }
}

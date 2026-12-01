<?php

namespace App\Modules\HardwareCatalog\Models;

class CaseSpec extends TypedSpecModel
{
    protected $table = 'case_specs';

    protected $fillable = [
        'component_id',
        'manufacturer_id',
        'release_year',
        'form_factors_supported',
        'max_gpu_length_mm',
        'max_cooler_height_mm',
        'radiator_support',
        'drive_bays',
        'fans_included',
    ];

    protected function casts(): array
    {
        return [
            'component_id' => 'integer',
            'manufacturer_id' => 'integer',
            'release_year' => 'integer',
            'max_gpu_length_mm' => 'integer',
            'max_cooler_height_mm' => 'integer',
            'fans_included' => 'integer',
        ];
    }
}

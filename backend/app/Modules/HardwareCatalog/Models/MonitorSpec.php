<?php

namespace App\Modules\HardwareCatalog\Models;

class MonitorSpec extends TypedSpecModel
{
    protected $table = 'monitor_specs';

    protected $fillable = [
        'component_id',
        'manufacturer_id',
        'release_year',
        'resolution',
        'refresh_hz',
        'panel_type',
        'size_in',
        'hdr',
        'color_gamut_srgb_pct',
        'response_ms',
    ];

    protected function casts(): array
    {
        return [
            'component_id' => 'integer',
            'manufacturer_id' => 'integer',
            'release_year' => 'integer',
            'refresh_hz' => 'integer',
            'size_in' => 'float',
            'color_gamut_srgb_pct' => 'integer',
            'response_ms' => 'float',
        ];
    }
}

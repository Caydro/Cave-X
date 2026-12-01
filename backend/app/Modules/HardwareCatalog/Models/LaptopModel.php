<?php

namespace App\Modules\HardwareCatalog\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class LaptopModel extends Model
{
    protected $table = 'laptop_models';

    protected $primaryKey = 'component_id';

    public $incrementing = false;

    protected $fillable = [
        'component_id',
        'series',
        'category',
        'screen_size_in',
        'resolution',
        'refresh_hz',
        'panel_type',
        'srgb_pct',
        'weight_kg',
        'battery_wh',
        'charger_w',
        'ports_json',
        'upgradeable_ram',
        'upgradeable_storage',
        'cooling_tier',
        'keyboard_layouts',
    ];

    protected function casts(): array
    {
        return [
            'component_id' => 'integer',
            'screen_size_in' => 'float',
            'refresh_hz' => 'integer',
            'srgb_pct' => 'integer',
            'weight_kg' => 'float',
            'battery_wh' => 'float',
            'charger_w' => 'integer',
            'ports_json' => 'array',
            'upgradeable_ram' => 'boolean',
            'upgradeable_storage' => 'boolean',
            'cooling_tier' => 'integer',
        ];
    }

    public function component(): BelongsTo
    {
        return $this->belongsTo(HardwareComponent::class, 'component_id');
    }

    public function configurations(): HasMany
    {
        return $this->hasMany(LaptopConfiguration::class, 'laptop_id', 'component_id');
    }
}

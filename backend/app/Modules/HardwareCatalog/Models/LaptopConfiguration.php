<?php

namespace App\Modules\HardwareCatalog\Models;

use App\Modules\Reports\Models\UserBuild;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class LaptopConfiguration extends Model
{
    protected $table = 'laptop_configurations';

    protected $fillable = [
        'laptop_id',
        'sku',
        'cpu_id',
        'gpu_id',
        'ram_gb',
        'ram_type',
        'ram_speed_mts',
        'ram_soldered',
        'storage_gb',
        'storage_kind',
        'gpu_tgp_w',
        'region',
    ];

    protected function casts(): array
    {
        return [
            'laptop_id' => 'integer',
            'cpu_id' => 'integer',
            'gpu_id' => 'integer',
            'ram_gb' => 'integer',
            'ram_speed_mts' => 'integer',
            'ram_soldered' => 'boolean',
            'storage_gb' => 'integer',
            'gpu_tgp_w' => 'integer',
        ];
    }

    public function laptop(): BelongsTo
    {
        return $this->belongsTo(LaptopModel::class, 'laptop_id', 'component_id');
    }

    public function cpu(): BelongsTo
    {
        return $this->belongsTo(HardwareComponent::class, 'cpu_id');
    }

    public function gpu(): BelongsTo
    {
        return $this->belongsTo(HardwareComponent::class, 'gpu_id');
    }

    public function userBuilds(): HasMany
    {
        return $this->hasMany(UserBuild::class, 'laptop_configuration_id');
    }
}

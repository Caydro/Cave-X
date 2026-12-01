<?php

namespace App\Modules\HardwareCatalog\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class ComponentType extends Model
{
    protected $table = 'component_types';

    protected $fillable = [
        'code',
        'name_en',
        'name_ar',
    ];

    public function hardwareComponents(): HasMany
    {
        return $this->hasMany(HardwareComponent::class, 'type_id');
    }
}

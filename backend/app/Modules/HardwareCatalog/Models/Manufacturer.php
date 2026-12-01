<?php

namespace App\Modules\HardwareCatalog\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Manufacturer extends Model
{
    protected $table = 'manufacturers';

    protected $fillable = [
        'name',
        'slug',
        'website',
        'logo_path',
    ];

    public function hardwareComponents(): HasMany
    {
        return $this->hasMany(HardwareComponent::class, 'manufacturer_id');
    }
}

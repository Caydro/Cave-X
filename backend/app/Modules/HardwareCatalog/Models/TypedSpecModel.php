<?php

namespace App\Modules\HardwareCatalog\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

abstract class TypedSpecModel extends Model
{
    protected $primaryKey = 'component_id';

    public $incrementing = false;

    public function component(): BelongsTo
    {
        return $this->belongsTo(HardwareComponent::class, 'component_id');
    }

    public function manufacturer(): BelongsTo
    {
        return $this->belongsTo(Manufacturer::class, 'manufacturer_id');
    }
}

<?php

namespace App\Modules\HardwareCatalog\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ComponentAlias extends Model
{
    protected $table = 'component_aliases';

    protected $fillable = [
        'component_id',
        'alias',
    ];

    protected function casts(): array
    {
        return [
            'component_id' => 'integer',
        ];
    }

    public function component(): BelongsTo
    {
        return $this->belongsTo(HardwareComponent::class, 'component_id');
    }
}

<?php

namespace App\Modules\Reports\Models;

use App\Modules\HardwareCatalog\Models\HardwareComponent;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class UserBuildItem extends Model
{
    protected $table = 'user_build_items';

    protected $primaryKey = 'build_id';

    public $incrementing = false;

    protected $fillable = [
        'build_id',
        'slot',
        'component_id',
        'quantity',
    ];

    protected function casts(): array
    {
        return [
            'build_id' => 'integer',
            'component_id' => 'integer',
            'quantity' => 'integer',
        ];
    }

    public function build(): BelongsTo
    {
        return $this->belongsTo(UserBuild::class, 'build_id');
    }

    public function component(): BelongsTo
    {
        return $this->belongsTo(HardwareComponent::class, 'component_id');
    }
}

<?php

namespace App\Modules\Scoring\Models;

use App\Modules\Scoring\Services\ComponentScoringService;
use Illuminate\Database\Eloquent\Model;

class ArchitectureFactor extends Model
{
    protected $table = 'architecture_factors';

    protected $fillable = [
        'type_code',
        'architecture',
        'ipc_or_efficiency_factor',
        'notes',
    ];

    protected function casts(): array
    {
        return [
            'ipc_or_efficiency_factor' => 'float',
        ];
    }

    protected static function booted(): void
    {
        static::saved(fn () => ComponentScoringService::clearArchitectureCache());
        static::deleted(fn () => ComponentScoringService::clearArchitectureCache());
    }
}

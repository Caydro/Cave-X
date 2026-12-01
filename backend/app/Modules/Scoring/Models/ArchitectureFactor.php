<?php

namespace App\Modules\Scoring\Models;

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
}

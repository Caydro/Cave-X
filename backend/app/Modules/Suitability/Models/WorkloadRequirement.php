<?php

namespace App\Modules\Suitability\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class WorkloadRequirement extends Model
{
    protected $table = 'workload_requirements';

    protected $fillable = [
        'workload_id',
        'requirement_key',
        'min_value',
        'recommended_value',
        'ideal_value',
        'severity',
        'explanation_en',
        'explanation_ar',
    ];

    protected function casts(): array
    {
        return [
            'workload_id' => 'integer',
            'min_value' => 'float',
            'recommended_value' => 'float',
            'ideal_value' => 'float',
        ];
    }

    public function workload(): BelongsTo
    {
        return $this->belongsTo(WorkloadProfile::class, 'workload_id');
    }
}

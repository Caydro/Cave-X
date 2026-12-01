<?php

namespace App\Modules\Suitability\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class WorkloadMetricWeight extends Model
{
    protected $table = 'workload_metric_weights';

    protected $primaryKey = 'workload_id';

    public $incrementing = false;

    protected $fillable = [
        'workload_id',
        'metric_key',
        'weight',
    ];

    protected function casts(): array
    {
        return [
            'workload_id' => 'integer',
            'weight' => 'float',
        ];
    }

    public function workload(): BelongsTo
    {
        return $this->belongsTo(WorkloadProfile::class, 'workload_id');
    }
}

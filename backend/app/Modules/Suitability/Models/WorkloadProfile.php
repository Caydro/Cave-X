<?php

namespace App\Modules\Suitability\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class WorkloadProfile extends Model
{
    protected $table = 'workload_profiles';

    protected $fillable = [
        'code',
        'name_en',
        'name_ar',
        'description_en',
        'description_ar',
        'icon',
        'is_core_mvp',
        'is_active',
        'ruleset_version',
    ];

    protected function casts(): array
    {
        return [
            'is_core_mvp' => 'boolean',
            'is_active' => 'boolean',
            'ruleset_version' => 'integer',
        ];
    }

    public function metricWeights(): HasMany
    {
        return $this->hasMany(WorkloadMetricWeight::class, 'workload_id');
    }

    public function requirements(): HasMany
    {
        return $this->hasMany(WorkloadRequirement::class, 'workload_id');
    }

    public function softwareTitles(): HasMany
    {
        return $this->hasMany(SoftwareTitle::class, 'workload_id');
    }
}

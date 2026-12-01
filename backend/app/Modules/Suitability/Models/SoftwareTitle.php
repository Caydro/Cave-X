<?php

namespace App\Modules\Suitability\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SoftwareTitle extends Model
{
    protected $table = 'software_titles';

    protected $fillable = [
        'name',
        'kind',
        'vendor',
        'release_year',
        'workload_id',
    ];

    protected function casts(): array
    {
        return [
            'release_year' => 'integer',
            'workload_id' => 'integer',
        ];
    }

    public function workload(): BelongsTo
    {
        return $this->belongsTo(WorkloadProfile::class, 'workload_id');
    }

    public function requirements(): HasMany
    {
        return $this->hasMany(SoftwareRequirement::class, 'software_id');
    }
}

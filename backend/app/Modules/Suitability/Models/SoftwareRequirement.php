<?php

namespace App\Modules\Suitability\Models;

use App\Modules\HardwareCatalog\Models\DataSource;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SoftwareRequirement extends Model
{
    protected $table = 'software_requirements';

    protected $fillable = [
        'software_id',
        'tier',
        'target_resolution',
        'target_fps',
        'min_cpu_single',
        'min_cpu_multi',
        'min_gpu_score',
        'min_vram_gb',
        'min_ram_gb',
        'storage_gb',
        'needs_ssd',
        'source_id',
    ];

    protected function casts(): array
    {
        return [
            'software_id' => 'integer',
            'target_fps' => 'integer',
            'min_cpu_single' => 'float',
            'min_cpu_multi' => 'float',
            'min_gpu_score' => 'float',
            'min_vram_gb' => 'float',
            'min_ram_gb' => 'integer',
            'storage_gb' => 'integer',
            'needs_ssd' => 'boolean',
            'source_id' => 'integer',
        ];
    }

    public function software(): BelongsTo
    {
        return $this->belongsTo(SoftwareTitle::class, 'software_id');
    }

    public function source(): BelongsTo
    {
        return $this->belongsTo(DataSource::class, 'source_id');
    }
}

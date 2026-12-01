<?php

namespace App\Modules\Scoring\Models;

use App\Modules\HardwareCatalog\Models\DataSource;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ComponentScore extends Model
{
    protected $table = 'component_scores';

    protected $fillable = [
        'component_id',
        'metric_key',
        'raw_value',
        'normalized_score',
        'confidence',
        'scoring_version',
        'source_id',
    ];

    protected function casts(): array
    {
        return [
            'component_id' => 'integer',
            'raw_value' => 'float',
            'normalized_score' => 'float',
            'scoring_version' => 'integer',
            'source_id' => 'integer',
        ];
    }

    public function component(): BelongsTo
    {
        return $this->belongsTo(HardwareComponent::class, 'component_id');
    }

    public function source(): BelongsTo
    {
        return $this->belongsTo(DataSource::class, 'source_id');
    }
}

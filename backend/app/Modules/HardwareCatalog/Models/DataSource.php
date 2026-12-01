<?php

namespace App\Modules\HardwareCatalog\Models;

use App\Modules\Scoring\Models\ComponentScore;
use App\Modules\Suitability\Models\SoftwareRequirement;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class DataSource extends Model
{
    protected $table = 'data_sources';

    protected $fillable = [
        'name',
        'type',
        'license_note',
        'url',
    ];

    public function hardwareComponents(): HasMany
    {
        return $this->hasMany(HardwareComponent::class, 'source_id');
    }

    public function componentScores(): HasMany
    {
        return $this->hasMany(ComponentScore::class, 'source_id');
    }

    public function softwareRequirements(): HasMany
    {
        return $this->hasMany(SoftwareRequirement::class, 'source_id');
    }

    public function importBatches(): HasMany
    {
        return $this->hasMany(ImportBatch::class, 'source_id');
    }
}

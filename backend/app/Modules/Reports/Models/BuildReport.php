<?php

namespace App\Modules\Reports\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class BuildReport extends Model
{
    protected $table = 'build_reports';

    protected $fillable = [
        'build_id',
        'build_hash',
        'scoring_version',
        'ruleset_version',
        'locale',
        'report_json',
        'generated_at',
    ];

    protected function casts(): array
    {
        return [
            'build_id' => 'integer',
            'scoring_version' => 'integer',
            'ruleset_version' => 'integer',
            'report_json' => 'array',
            'generated_at' => 'datetime',
        ];
    }

    public function build(): BelongsTo
    {
        return $this->belongsTo(UserBuild::class, 'build_id');
    }
}

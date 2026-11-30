<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SavedBuild extends Model
{
    use HasFactory;

    protected $fillable = [
        'uuid',
        'user_id',
        'share_code',
        'title',
        'description',
        'total_price_piastres',
        'total_tdp_watts',
        'recommended_psu_watts',
        'is_compatible',
        'compatibility_notes',
    ];

    protected $casts = [
        'total_price_piastres' => 'integer',
        'total_tdp_watts' => 'integer',
        'recommended_psu_watts' => 'integer',
        'is_compatible' => 'boolean',
        'compatibility_notes' => 'array',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function items(): HasMany
    {
        return $this->hasMany(SavedBuildItem::class);
    }
}

<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SavedBuildItem extends Model
{
    use HasFactory;

    protected $fillable = [
        'saved_build_id',
        'product_id',
        'slot_key',
        'quantity',
        'unit_price_piastres',
    ];

    protected $casts = [
        'quantity' => 'integer',
        'unit_price_piastres' => 'integer',
    ];

    public function savedBuild(): BelongsTo
    {
        return $this->belongsTo(SavedBuild::class);
    }

    public function product(): BelongsTo
    {
        return $this->belongsTo(Product::class);
    }
}

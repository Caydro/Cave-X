<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class OrderItem extends Model
{
    use HasFactory;

    protected $fillable = [
        'order_id',
        'product_id',
        'variant_id',
        'snapshot_product_name',
        'snapshot_sku',
        'snapshot_image_url',
        'unit_price_piastres',
        'tax_rate_percent',
        'quantity',
        'total_piastres',
    ];

    protected function casts(): array
    {
        return [
            'unit_price_piastres' => 'integer',
            'tax_rate_percent' => 'decimal:2',
            'quantity' => 'integer',
            'total_piastres' => 'integer',
        ];
    }

    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class);
    }

    public function product(): BelongsTo
    {
        return $this->belongsTo(Product::class);
    }

    public function variant(): BelongsTo
    {
        return $this->belongsTo(ProductVariant::class);
    }
}

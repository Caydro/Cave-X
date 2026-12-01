<?php

namespace App\Modules\HardwareCatalog\Models;

use App\Models\Product;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class StoreProductHardwareLink extends Model
{
    protected $table = 'store_product_hardware_links';

    protected $fillable = [
        'store_product_id',
        'hardware_component_id',
        'is_primary',
        'notes',
    ];

    protected function casts(): array
    {
        return [
            'store_product_id' => 'integer',
            'hardware_component_id' => 'integer',
            'is_primary' => 'boolean',
        ];
    }

    public function storeProduct(): BelongsTo
    {
        return $this->belongsTo(Product::class, 'store_product_id');
    }

    public function hardwareComponent(): BelongsTo
    {
        return $this->belongsTo(HardwareComponent::class, 'hardware_component_id');
    }
}

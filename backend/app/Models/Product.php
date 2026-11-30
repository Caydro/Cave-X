<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Str;

class Product extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = [
        'uuid',
        'category_id',
        'brand_id',
        'slug',
        'sku',
        'barcode',
        'name_en',
        'name_ar',
        'description_en',
        'description_ar',
        'base_price_piastres',
        'sale_price_piastres',
        'cost_price_piastres',
        'is_active',
        'is_featured',
        'is_cave_original',
        'warranty_months',
        'returnable',
        'view_count',
    ];

    protected function casts(): array
    {
        return [
            'base_price_piastres' => 'integer',
            'sale_price_piastres' => 'integer',
            'cost_price_piastres' => 'integer',
            'is_active' => 'boolean',
            'is_featured' => 'boolean',
            'is_cave_original' => 'boolean',
            'warranty_months' => 'integer',
            'returnable' => 'boolean',
            'view_count' => 'integer',
        ];
    }

    protected static function booted(): void
    {
        static::creating(function (Product $product) {
            if (empty($product->uuid)) {
                $product->uuid = (string) Str::uuid();
            }
        });
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function brand(): BelongsTo
    {
        return $this->belongsTo(Brand::class);
    }

    public function variants(): HasMany
    {
        return $this->hasMany(ProductVariant::class);
    }

    public function attributes(): HasMany
    {
        return $this->hasMany(ProductAttribute::class);
    }

    public function images(): HasMany
    {
        return $this->hasMany(ProductImage::class)->orderBy('sort_order');
    }

    public function primaryImage(): HasOne
    {
        return $this->hasOne(ProductImage::class)->where('is_primary', true);
    }

    public function inventory(): HasOne
    {
        return $this->hasOne(Inventory::class);
    }

    public function isInStock(): bool
    {
        return ($this->inventory?->quantity_on_hand ?? 0) > ($this->inventory?->quantity_reserved ?? 0);
    }

    public function scopeActive(Builder $query): Builder
    {
        return $query->where('is_active', true);
    }

    public function scopeFeatured(Builder $query): Builder
    {
        return $query->where('is_featured', true);
    }

    public function scopeCaveOriginals(Builder $query): Builder
    {
        return $query->where('is_cave_original', true);
    }
}

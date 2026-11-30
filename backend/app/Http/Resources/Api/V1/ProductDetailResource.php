<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ProductDetailResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $locale = $request->header('Accept-Language', 'en');
        $isArabic = str_starts_with(strtolower($locale), 'ar');

        $basePrice = $this->base_price_piastres;
        $salePrice = $this->sale_price_piastres;
        $effectivePrice = $salePrice ?? $basePrice;

        $discountPercent = null;
        if ($salePrice !== null && $salePrice < $basePrice && $basePrice > 0) {
            $discountPercent = (int) round((($basePrice - $salePrice) / $basePrice) * 100);
        }

        $stockStatus = $this->inventory?->stock_status ?? 'in_stock';
        $availableStock = $this->inventory?->available_stock ?? 0;

        return [
            'id' => $this->id,
            'uuid' => $this->uuid,
            'slug' => $this->slug,
            'sku' => $this->sku,
            'barcode' => $this->barcode,
            'name' => $isArabic ? $this->name_ar : $this->name_en,
            'name_en' => $this->name_en,
            'name_ar' => $this->name_ar,
            'description' => $isArabic ? $this->description_ar : $this->description_en,
            'description_en' => $this->description_en,
            'description_ar' => $this->description_ar,
            'brand' => new BrandResource($this->whenLoaded('brand')),
            'category' => new CategoryResource($this->whenLoaded('category')),
            'base_price_piastres' => $basePrice,
            'sale_price_piastres' => $salePrice,
            'effective_price_piastres' => $effectivePrice,
            'discount_percent' => $discountPercent,
            'currency' => 'EGP',
            'warranty_months' => $this->warranty_months,
            'returnable' => $this->returnable,
            'stock_status' => $stockStatus,
            'available_stock' => $availableStock,
            'is_featured' => $this->is_featured,
            'is_cave_original' => $this->is_cave_original,
            'images' => $this->images->map(function ($img) {
                return [
                    'id' => $img->id,
                    'url' => $img->image_url,
                    'thumbnail_url' => $img->thumbnail_url ?? $img->image_url,
                    'is_primary' => $img->is_primary,
                    'sort_order' => $img->sort_order,
                ];
            }),
            'specifications' => $this->attributes->map(function ($attr) {
                return [
                    'key' => $attr->attribute_key,
                    'value' => $attr->attribute_value,
                    'unit' => $attr->attribute_unit,
                    'is_filterable' => $attr->is_filterable,
                ];
            }),
            'variants' => $this->variants->map(function ($variant) {
                return [
                    'id' => $variant->id,
                    'uuid' => $variant->uuid,
                    'name_en' => $variant->name_en,
                    'name_ar' => $variant->name_ar,
                    'sku' => $variant->sku,
                    'additional_price_piastres' => $variant->additional_price_piastres,
                ];
            }),
            'view_count' => $this->view_count,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}

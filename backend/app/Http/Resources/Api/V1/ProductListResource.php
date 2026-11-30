<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ProductListResource extends JsonResource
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
        $primaryImageUrl = $this->primaryImage?->image_url ?? $this->images->first()?->image_url;

        return [
            'id' => $this->id,
            'uuid' => $this->uuid,
            'slug' => $this->slug,
            'sku' => $this->sku,
            'name' => $isArabic ? $this->name_ar : $this->name_en,
            'name_en' => $this->name_en,
            'name_ar' => $this->name_ar,
            'brand' => [
                'id' => $this->brand?->id,
                'name' => $this->brand?->name,
                'slug' => $this->brand?->slug,
            ],
            'category' => [
                'id' => $this->category?->id,
                'name' => $isArabic ? $this->category?->name_ar : $this->category?->name_en,
                'slug' => $this->category?->slug,
            ],
            'base_price_piastres' => $basePrice,
            'sale_price_piastres' => $salePrice,
            'effective_price_piastres' => $effectivePrice,
            'discount_percent' => $discountPercent,
            'currency' => 'EGP',
            'primary_image_url' => $primaryImageUrl,
            'stock_status' => $stockStatus,
            'is_featured' => $this->is_featured,
            'is_cave_original' => $this->is_cave_original,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}

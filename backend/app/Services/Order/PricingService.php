<?php

namespace App\Services\Order;

use App\Models\Cart;

class PricingService
{
    public const VAT_PERCENT = 14;

    public const STANDARD_SHIPPING_PIASTRES = 5000; // 50 EGP

    public const FREE_SHIPPING_THRESHOLD_PIASTRES = 100000; // 1,000 EGP

    /**
     * Calculate pricing and enrich cart items with server-verified prices and stock status.
     */
    public function calculateCart(Cart $cart, int $discountPiastres = 0): array
    {
        $cart->loadMissing([
            'items.product.primaryImage',
            'items.product.brand',
            'items.product.inventory',
            'items.variant.inventory',
        ]);

        $subtotalPiastres = 0;
        $totalItemsCount = 0;
        $formattedItems = [];

        foreach ($cart->items as $item) {
            $product = $item->product;
            if (! $product || ! $product->is_active) {
                continue;
            }

            $variant = $item->variant;
            $additionalPrice = $variant ? ($variant->additional_price_piastres ?? 0) : 0;

            $unitPrice = ($product->sale_price_piastres ?? $product->base_price_piastres) + $additionalPrice;
            $originalPrice = $product->base_price_piastres + $additionalPrice;
            $lineTotal = $unitPrice * $item->quantity;

            // Determine stock availability
            $availableStock = $variant
                ? ($variant->inventory?->available_stock ?? 0)
                : ($product->inventory?->available_stock ?? 0);

            $subtotalPiastres += $lineTotal;
            $totalItemsCount += $item->quantity;

            $formattedItems[] = [
                'id' => $item->id,
                'product_id' => $product->id,
                'variant_id' => $variant?->id,
                'name_en' => $product->name_en,
                'name_ar' => $product->name_ar,
                'brand_name' => $product->brand?->name,
                'slug' => $product->slug,
                'sku' => $variant?->sku ?? $product->sku,
                'primary_image_url' => $product->primaryImage?->image_url,
                'unit_price_piastres' => $unitPrice,
                'original_price_piastres' => $originalPrice,
                'quantity' => $item->quantity,
                'total_price_piastres' => $lineTotal,
                'available_stock' => $availableStock,
                'is_in_stock' => $availableStock >= $item->quantity,
            ];
        }

        $taxableAmount = max(0, $subtotalPiastres - $discountPiastres);
        $taxPiastres = (int) round(($taxableAmount * self::VAT_PERCENT) / 100);

        $shippingFeePiastres = 0;
        if ($totalItemsCount > 0) {
            $shippingFeePiastres = ($subtotalPiastres >= self::FREE_SHIPPING_THRESHOLD_PIASTRES)
                ? 0
                : self::STANDARD_SHIPPING_PIASTRES;
        }

        $totalPiastres = $taxableAmount + $taxPiastres + $shippingFeePiastres;

        return [
            'cart_id' => $cart->id,
            'cart_uuid' => $cart->uuid,
            'currency' => 'EGP',
            'tax_rate_percent' => self::VAT_PERCENT,
            'subtotal_piastres' => $subtotalPiastres,
            'discount_piastres' => $discountPiastres,
            'tax_piastres' => $taxPiastres,
            'shipping_fee_piastres' => $shippingFeePiastres,
            'total_piastres' => $totalPiastres,
            'items_count' => $totalItemsCount,
            'free_shipping_threshold_piastres' => self::FREE_SHIPPING_THRESHOLD_PIASTRES,
            'items' => $formattedItems,
        ];
    }
}

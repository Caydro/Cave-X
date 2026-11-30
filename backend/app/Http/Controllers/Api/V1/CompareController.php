<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\CompareItem;
use App\Models\Product;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CompareController extends Controller
{
    public const MAX_COMPARE_ITEMS = 3;

    /**
     * Resolve the query for the user or guest compare items.
     */
    protected function getCompareQuery(Request $request)
    {
        $user = $request->user('sanctum');

        if ($user) {
            return CompareItem::where('user_id', $user->id);
        }

        $guestId = $request->header('X-Guest-Id') ?: $request->input('guest_id');

        return CompareItem::where('guest_id', $guestId ?: 'guest_none');
    }

    /**
     * Get compared products and unified specification matrix.
     */
    public function index(Request $request): JsonResponse
    {
        $items = $this->getCompareQuery($request)
            ->with(['product.brand', 'product.category', 'product.primaryImage', 'product.inventory', 'product.attributes'])
            ->get();

        $products = $items->pluck('product')->filter(fn ($p) => $p !== null && $p->is_active)->values();

        // Build comparison matrix
        $allAttributeKeys = [];
        $attributeMeta = [];

        foreach ($products as $product) {
            foreach ($product->attributes as $attr) {
                $allAttributeKeys[$attr->name_en] = true;
                if (! isset($attributeMeta[$attr->name_en])) {
                    $attributeMeta[$attr->name_en] = [
                        'name_en' => $attr->name_en,
                        'name_ar' => $attr->name_ar ?? $attr->name_en,
                    ];
                }
            }
        }

        $matrix = [];
        foreach (array_keys($allAttributeKeys) as $attrName) {
            $rowValues = [];
            foreach ($products as $product) {
                $attr = $product->attributes->firstWhere('name_en', $attrName);
                $rowValues[$product->id] = $attr ? $attr->value : '—';
            }

            $matrix[] = [
                'name_en' => $attributeMeta[$attrName]['name_en'],
                'name_ar' => $attributeMeta[$attrName]['name_ar'],
                'values' => $rowValues,
            ];
        }

        $formattedProducts = $products->map(function ($product) {
            $effectivePrice = $product->sale_price_piastres ?? $product->base_price_piastres;

            return [
                'id' => $product->id,
                'uuid' => $product->uuid,
                'name_en' => $product->name_en,
                'name_ar' => $product->name_ar,
                'brand' => $product->brand ? ['id' => $product->brand->id, 'name' => $product->brand->name] : null,
                'category' => $product->category ? ['id' => $product->category->id, 'name_en' => $product->category->name_en] : null,
                'base_price_piastres' => $product->base_price_piastres,
                'sale_price_piastres' => $product->sale_price_piastres,
                'effective_price_piastres' => $effectivePrice,
                'primary_image_url' => $product->primaryImage?->image_url,
                'stock_status' => $product->inventory?->stock_status ?? 'out_of_stock',
                'available_stock' => $product->inventory?->available_stock ?? 0,
                'warranty_months' => $product->warranty_months,
            ];
        });

        return ApiResponse::success([
            'count' => $products->count(),
            'max_allowed' => self::MAX_COMPARE_ITEMS,
            'products' => $formattedProducts,
            'matrix' => $matrix,
        ]);
    }

    /**
     * Toggle a product in compare list (max 3).
     */
    public function toggle(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'product_id' => 'required|exists:products,id',
            'guest_id' => 'nullable|string',
        ]);

        $user = $request->user('sanctum');
        $guestId = $user ? null : ($request->header('X-Guest-Id') ?: $request->input('guest_id') ?: 'guest_default');

        $query = CompareItem::where('product_id', $validated['product_id']);
        if ($user) {
            $query->where('user_id', $user->id);
        } else {
            $query->where('guest_id', $guestId);
        }

        $existing = $query->first();

        if ($existing) {
            $existing->delete();

            return ApiResponse::success([
                'product_id' => $validated['product_id'],
                'is_in_compare' => false,
            ], 'Product removed from comparison list.');
        }

        // Check max limit
        $countQuery = CompareItem::query();
        if ($user) {
            $countQuery->where('user_id', $user->id);
        } else {
            $countQuery->where('guest_id', $guestId);
        }

        if ($countQuery->count() >= self::MAX_COMPARE_ITEMS) {
            return ApiResponse::error(
                'You can compare a maximum of 3 products at a time.',
                422,
                ['max_allowed' => self::MAX_COMPARE_ITEMS]
            );
        }

        CompareItem::create([
            'user_id' => $user?->id,
            'guest_id' => $guestId,
            'product_id' => $validated['product_id'],
        ]);

        return ApiResponse::success([
            'product_id' => $validated['product_id'],
            'is_in_compare' => true,
        ], 'Product added to comparison list.', 201);
    }

    /**
     * Remove a product from compare.
     */
    public function remove(Request $request, int $productId): JsonResponse
    {
        $query = $this->getCompareQuery($request)->where('product_id', $productId);
        $query->delete();

        return ApiResponse::success(null, 'Product removed from comparison.');
    }

    /**
     * Clear all compared products.
     */
    public function clear(Request $request): JsonResponse
    {
        $this->getCompareQuery($request)->delete();

        return ApiResponse::success(null, 'Comparison list cleared.');
    }
}

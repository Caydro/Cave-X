<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\ProductListResource;
use App\Models\Product;
use App\Models\Wishlist;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class WishlistController extends Controller
{
    /**
     * Get user's wishlist products.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $wishlists = Wishlist::where('user_id', $user->id)
            ->with(['product.brand', 'product.category', 'product.primaryImage', 'product.inventory'])
            ->latest()
            ->get();

        $products = $wishlists->pluck('product')->filter(fn ($p) => $p !== null && $p->is_active);

        return ApiResponse::success(
            ProductListResource::collection($products),
            'Wishlist retrieved successfully.'
        );
    }

    /**
     * Toggle a product in user's wishlist.
     */
    public function toggle(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'product_id' => 'required|exists:products,id',
        ]);

        $user = $request->user();
        $productId = $validated['product_id'];

        $existing = Wishlist::where('user_id', $user->id)
            ->where('product_id', $productId)
            ->first();

        if ($existing) {
            $existing->delete();

            return ApiResponse::success([
                'product_id' => $productId,
                'is_in_wishlist' => false,
            ], 'Product removed from wishlist.');
        }

        Wishlist::create([
            'user_id' => $user->id,
            'product_id' => $productId,
        ]);

        return ApiResponse::success([
            'product_id' => $productId,
            'is_in_wishlist' => true,
        ], 'Product added to wishlist.', 201);
    }
}

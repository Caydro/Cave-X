<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\CategoryResource;
use App\Http\Resources\Api\V1\ProductListResource;
use App\Models\Category;
use App\Models\Product;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;

class HomeController extends Controller
{
    /**
     * Aggregated dynamic Home Screen sections.
     */
    public function sections(): JsonResponse
    {
        // 1. Flash Deals (items on sale)
        $flashDeals = Product::active()
            ->whereNotNull('sale_price_piastres')
            ->whereColumn('sale_price_piastres', '<', 'base_price_piastres')
            ->with(['brand', 'category', 'primaryImage', 'inventory'])
            ->limit(6)
            ->get();

        // 2. Featured Categories
        $categories = Category::whereNull('parent_id')
            ->where('is_active', true)
            ->orderBy('sort_order')
            ->limit(8)
            ->get();

        // 3. Top Sellers / Popular
        $topSellers = Product::active()
            ->with(['brand', 'category', 'primaryImage', 'inventory'])
            ->orderBy('view_count', 'desc')
            ->limit(8)
            ->get();

        // 4. Cave X Originals Line
        $caveOriginals = Product::active()
            ->caveOriginals()
            ->with(['brand', 'category', 'primaryImage', 'inventory'])
            ->limit(6)
            ->get();

        return ApiResponse::success(
            data: [
                'server_time' => now()->toISOString(),
                'flash_deals' => ProductListResource::collection($flashDeals),
                'categories' => CategoryResource::collection($categories),
                'top_sellers' => ProductListResource::collection($topSellers),
                'cave_originals' => ProductListResource::collection($caveOriginals),
            ],
            message: 'Home sections retrieved successfully'
        );
    }
}

<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\ProductListResource;
use App\Models\Brand;
use App\Models\Category;
use App\Models\Product;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class SearchController extends Controller
{
    /**
     * Search products with query and facet filters.
     */
    public function search(Request $request): JsonResponse
    {
        $queryText = trim((string) $request->input('q', ''));

        $query = Product::active()
            ->with(['brand', 'category', 'primaryImage', 'inventory']);

        if (! empty($queryText)) {
            $query->where(function ($q) use ($queryText) {
                $q->where('name_en', 'LIKE', "%{$queryText}%")
                    ->orWhere('name_ar', 'LIKE', "%{$queryText}%")
                    ->orWhere('sku', 'LIKE', "%{$queryText}%")
                    ->orWhereHas('brand', fn ($b) => $b->where('name', 'LIKE', "%{$queryText}%"))
                    ->orWhereHas('category', fn ($c) => $c->where('name_en', 'LIKE', "%{$queryText}%")->orWhere('name_ar', 'LIKE', "%{$queryText}%"));
            });
        }

        // Apply any category/brand filters passed to search
        if ($request->filled('category_id')) {
            $query->where('category_id', $request->input('category_id'));
        }
        if ($request->filled('brand_id')) {
            $query->where('brand_id', $request->input('brand_id'));
        }

        $perPage = min((int) $request->input('per_page', 15), 50);
        $paginator = $query->paginate($perPage);

        // Calculate Facet summaries for search refinements
        $facets = [
            'total_matches' => $paginator->total(),
            'categories' => Category::where('is_active', true)
                ->whereHas('products', fn ($p) => $p->active())
                ->select(['id', 'slug', 'name_en', 'name_ar'])
                ->get(),
            'brands' => Brand::where('is_active', true)
                ->whereHas('products', fn ($p) => $p->active())
                ->select(['id', 'slug', 'name'])
                ->get(),
        ];

        return ApiResponse::success(
            data: [
                'query' => $queryText,
                'items' => ProductListResource::collection($paginator->items()),
                'facets' => $facets,
            ],
            message: 'Search results retrieved',
            meta: [
                'current_page' => $paginator->currentPage(),
                'last_page' => $paginator->lastPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
            ]
        );
    }

    /**
     * Fast search suggestions for instant autocompletion in search bar.
     */
    public function suggestions(Request $request): JsonResponse
    {
        $queryText = trim((string) $request->input('q', ''));

        if (mb_strlen($queryText) < 2) {
            return ApiResponse::success(
                data: [
                    'products' => [],
                    'categories' => [],
                    'brands' => [],
                ]
            );
        }

        $products = Product::active()
            ->with(['primaryImage', 'brand'])
            ->where(function ($q) use ($queryText) {
                $q->where('name_en', 'LIKE', "%{$queryText}%")
                    ->orWhere('name_ar', 'LIKE', "%{$queryText}%")
                    ->orWhere('sku', 'LIKE', "%{$queryText}%");
            })
            ->limit(5)
            ->get();

        $categories = Category::where('is_active', true)
            ->where(function ($q) use ($queryText) {
                $q->where('name_en', 'LIKE', "%{$queryText}%")
                    ->orWhere('name_ar', 'LIKE', "%{$queryText}%");
            })
            ->limit(4)
            ->get(['id', 'slug', 'name_en', 'name_ar']);

        $brands = Brand::where('is_active', true)
            ->where('name', 'LIKE', "%{$queryText}%")
            ->limit(4)
            ->get(['id', 'slug', 'name']);

        return ApiResponse::success(
            data: [
                'products' => ProductListResource::collection($products),
                'categories' => $categories,
                'brands' => $brands,
            ],
            message: 'Suggestions retrieved'
        );
    }
}

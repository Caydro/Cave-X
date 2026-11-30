<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\ProductDetailResource;
use App\Http\Resources\Api\V1\ProductListResource;
use App\Models\Product;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ProductController extends Controller
{
    /**
     * List paginated products with filtering and sorting.
     */
    public function index(Request $request): JsonResponse
    {
        $query = Product::active()
            ->with(['brand', 'category', 'primaryImage', 'images', 'inventory']);

        // Filter by Category
        if ($request->filled('category_id')) {
            $query->where('category_id', $request->input('category_id'));
        } elseif ($request->filled('category_slug')) {
            $query->whereHas('category', fn ($q) => $q->where('slug', $request->input('category_slug')));
        }

        // Filter by Brand
        if ($request->filled('brand_id')) {
            $query->where('brand_id', $request->input('brand_id'));
        } elseif ($request->filled('brand_slug')) {
            $query->whereHas('brand', fn ($q) => $q->where('slug', $request->input('brand_slug')));
        }

        // Filter by Price range (in piastres)
        if ($request->filled('min_price')) {
            $min = (int) $request->input('min_price');
            $query->whereRaw('COALESCE(sale_price_piastres, base_price_piastres) >= ?', [$min]);
        }
        if ($request->filled('max_price')) {
            $max = (int) $request->input('max_price');
            $query->whereRaw('COALESCE(sale_price_piastres, base_price_piastres) <= ?', [$max]);
        }

        // Filter by Special Flags
        if ($request->boolean('is_featured')) {
            $query->featured();
        }
        if ($request->boolean('is_cave_original')) {
            $query->caveOriginals();
        }

        // Filter by Stock Status
        if ($request->boolean('in_stock')) {
            $query->whereHas('inventory', fn ($q) => $q->whereRaw('quantity_on_hand > quantity_reserved'));
        }

        // Dynamic Specification Filters: specs[socket]=AM5, specs[memory_type]=DDR5
        if ($request->has('specs') && is_array($request->input('specs'))) {
            foreach ($request->input('specs') as $key => $value) {
                if (! empty($value)) {
                    $query->whereHas('attributes', function ($q) use ($key, $value) {
                        $q->where('attribute_key', $key)->where('attribute_value', $value);
                    });
                }
            }
        }

        // Sorting
        $sort = $request->input('sort', 'newest');
        match ($sort) {
            'price_asc' => $query->orderByRaw('COALESCE(sale_price_piastres, base_price_piastres) ASC'),
            'price_desc' => $query->orderByRaw('COALESCE(sale_price_piastres, base_price_piastres) DESC'),
            'popular' => $query->orderBy('view_count', 'desc'),
            default => $query->latest('id'),
        };

        // Pagination (capped at 50)
        $perPage = min((int) $request->input('per_page', 15), 50);
        $paginator = $query->paginate($perPage);

        return ApiResponse::success(
            data: ProductListResource::collection($paginator->items()),
            message: 'Products retrieved successfully',
            meta: [
                'current_page' => $paginator->currentPage(),
                'last_page' => $paginator->lastPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
            ]
        );
    }

    /**
     * Get single product details by id or slug.
     */
    public function show(string $idOrSlug): JsonResponse
    {
        $product = Product::active()
            ->with(['brand', 'category', 'images', 'attributes', 'variants', 'inventory'])
            ->where(function ($q) use ($idOrSlug) {
                if (is_numeric($idOrSlug)) {
                    $q->where('id', $idOrSlug);
                } else {
                    $q->where('slug', $idOrSlug)->orWhere('uuid', $idOrSlug);
                }
            })
            ->first();

        if (! $product) {
            return ApiResponse::error(
                message: 'Product not found',
                code: 404
            );
        }

        // Increment view count asynchronously
        $product->increment('view_count');

        return ApiResponse::success(
            data: new ProductDetailResource($product),
            message: 'Product details retrieved successfully'
        );
    }

    /**
     * Quick Barcode / SKU Scan Lookup.
     */
    public function byBarcode(string $code): JsonResponse
    {
        $product = Product::active()
            ->with(['brand', 'category', 'images', 'attributes', 'variants', 'inventory'])
            ->where('barcode', $code)
            ->orWhere('sku', $code)
            ->first();

        if (! $product) {
            return ApiResponse::error(
                message: "No product found matching barcode or SKU: {$code}",
                code: 404
            );
        }

        return ApiResponse::success(
            data: new ProductDetailResource($product),
            message: 'Product retrieved via barcode scan'
        );
    }
}

<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\CategoryResource;
use App\Models\Category;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Cache;

class CategoryController extends Controller
{
    /**
     * Get active category tree (cached for 1 hour).
     */
    public function index(): JsonResponse
    {
        $categories = Cache::remember('categories_tree', 3600, function () {
            return Category::whereNull('parent_id')
                ->where('is_active', true)
                ->with(['children' => fn ($q) => $q->where('is_active', true)])
                ->orderBy('sort_order')
                ->get();
        });

        return ApiResponse::success(
            data: CategoryResource::collection($categories),
            message: 'Categories retrieved successfully'
        );
    }
}

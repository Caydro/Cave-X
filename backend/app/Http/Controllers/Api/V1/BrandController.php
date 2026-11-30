<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\BrandResource;
use App\Models\Brand;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Cache;

class BrandController extends Controller
{
    /**
     * Get all active brands (cached for 1 hour).
     */
    public function index(): JsonResponse
    {
        $brands = Cache::remember('brands_list', 3600, function () {
            return Brand::where('is_active', true)
                ->orderBy('name')
                ->get();
        });

        return ApiResponse::success(
            data: BrandResource::collection($brands),
            message: 'Brands retrieved successfully'
        );
    }
}

<?php

namespace App\Http\Controllers\Api\V1\Hardware;

use App\Http\Controllers\Controller;
use App\Modules\HardwareCatalog\Services\LaptopCatalogService;
use App\Modules\HardwareCatalog\Services\SignedCursorPaginator;
use App\Support\ApiResponse;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class LaptopCatalogController extends Controller
{
    public function __construct(
        private readonly LaptopCatalogService $laptopCatalog,
    ) {}

    public function index(Request $request): JsonResponse
    {
        $filters = $request->only([
            'category',
            'ram_gb',
            'min_refresh_hz',
            'max_weight_kg',
            'search',
            'manufacturer_id',
        ]);

        $cursor = $request->query('cursor');
        $limit = (int) $request->query('limit', (string) SignedCursorPaginator::DEFAULT_LIMIT);
        $sort = (string) $request->query('sort', 'newest');

        $result = $this->laptopCatalog->list(
            filters: $filters,
            cursor: is_string($cursor) ? $cursor : null,
            limit: $limit,
            sort: $sort,
        );

        return ApiResponse::success(
            data: $result['items'],
            message: 'Laptops retrieved successfully',
            meta: $result['meta'],
        );
    }

    public function show(Request $request, string $slug): JsonResponse
    {
        $locale = (string) ($request->query('locale', $request->header('Accept-Language', 'en')));
        $locale = str_starts_with(strtolower($locale), 'ar') ? 'ar' : 'en';

        try {
            $detail = $this->laptopCatalog->getDetailBySlug($slug, $locale);
        } catch (ModelNotFoundException) {
            return ApiResponse::error('Laptop not found', 404);
        }

        return ApiResponse::success(
            data: $detail,
            message: 'Laptop retrieved successfully',
        );
    }
}

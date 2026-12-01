<?php

namespace App\Http\Controllers\Api\V1\Hardware;

use App\Http\Controllers\Controller;
use App\Modules\HardwareCatalog\Contracts\HardwareSearchInterface;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Services\HardwareExplorerService;
use App\Modules\HardwareCatalog\Services\SignedCursorPaginator;
use App\Support\ApiResponse;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class HardwareExplorerController extends Controller
{
    public function __construct(
        private readonly HardwareExplorerService $explorer,
        private readonly HardwareSearchInterface $searchDriver,
    ) {}

    public function types(): JsonResponse
    {
        $types = $this->explorer->getTypesWithCounts();

        return ApiResponse::success(
            data: $types,
            message: 'Hardware types retrieved successfully',
        );
    }

    public function facets(string $type): JsonResponse
    {
        try {
            $facets = $this->explorer->getFacets($type);
        } catch (ModelNotFoundException) {
            return ApiResponse::error('Hardware type not found', 404);
        }

        return ApiResponse::success(
            data: $facets,
            message: 'Hardware facets retrieved successfully',
        );
    }

    public function index(Request $request, string $type): JsonResponse
    {
        $filters = $request->only([
            'manufacturer_id',
            'release_year',
            'year_min',
            'year_max',
            'segment',
            'data_status',
            'specs',
        ]);

        $cursor = $request->query('cursor');
        $limit = (int) $request->query('limit', (string) SignedCursorPaginator::DEFAULT_LIMIT);
        $sort = (string) $request->query('sort', 'newest');

        try {
            $result = $this->explorer->listByType(
                typeCode: $type,
                filters: $filters,
                cursor: is_string($cursor) ? $cursor : null,
                limit: $limit,
                sort: $sort,
            );
        } catch (ModelNotFoundException) {
            return ApiResponse::error('Hardware type not found', 404);
        }

        return ApiResponse::success(
            data: $result['items'],
            message: 'Hardware components retrieved successfully',
            meta: array_merge($result['meta'], [
                'type' => $result['type'],
            ]),
        );
    }

    public function show(string $type, string $slug): JsonResponse
    {
        try {
            $detail = $this->explorer->getDetailBySlug($type, $slug);
        } catch (ModelNotFoundException) {
            return ApiResponse::error('Hardware component not found', 404);
        }

        return ApiResponse::success(
            data: $detail,
            message: 'Hardware component retrieved successfully',
        );
    }

    public function similar(Request $request, int $id): JsonResponse
    {
        $cursor = $request->query('cursor');
        $limit = (int) $request->query('limit', '10');

        try {
            $result = $this->explorer->getSimilar(
                id: $id,
                cursor: is_string($cursor) ? $cursor : null,
                limit: $limit,
            );
        } catch (ModelNotFoundException) {
            return ApiResponse::error('Hardware component not found', 404);
        }

        return ApiResponse::success(
            data: $result['items'],
            message: 'Similar hardware components retrieved successfully',
            meta: $result['meta'],
        );
    }

    public function search(Request $request): JsonResponse
    {
        $query = (string) $request->query('q', '');
        $type = $request->query('type');
        $cursor = $request->query('cursor');
        $limit = (int) $request->query('limit', (string) SignedCursorPaginator::DEFAULT_LIMIT);

        $result = $this->searchDriver->search(
            query: $query,
            typeCode: is_string($type) ? $type : null,
            cursor: is_string($cursor) ? $cursor : null,
            limit: $limit,
        );

        $items = $result['items']
            ->map(fn (HardwareComponent $item): array => $this->explorer->formatListItem($item))
            ->values()
            ->all();

        return ApiResponse::success(
            data: $items,
            message: 'Hardware search results retrieved successfully',
            meta: $result['meta'],
        );
    }
}

<?php

namespace App\Http\Controllers\Api\V1\Hardware;

use App\Http\Controllers\Controller;
use App\Modules\Compatibility\CompatibilityCheckerService;
use App\Modules\Compatibility\Scopes\CompatibilityQueryFilter;
use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Services\HardwareExplorerService;
use App\Modules\HardwareCatalog\Services\SignedCursorPaginator;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class BuilderCompatibilityController extends Controller
{
    private const LIST_COLUMNS = [
        'hardware_components.id',
        'hardware_components.type_id',
        'hardware_components.manufacturer_id',
        'hardware_components.family',
        'hardware_components.model',
        'hardware_components.display_name',
        'hardware_components.slug',
        'hardware_components.segment',
        'hardware_components.release_year',
        'hardware_components.msrp_usd_cents',
        'hardware_components.image_path',
        'hardware_components.list_summary_json',
        'hardware_components.completeness_score',
        'hardware_components.data_status',
    ];

    public function __construct(
        private readonly CompatibilityQueryFilter $compatibilityFilter,
        private readonly CompatibilityCheckerService $checker,
        private readonly SignedCursorPaginator $paginator,
        private readonly HardwareExplorerService $explorer,
    ) {}

    public function components(Request $request, string $type): JsonResponse
    {
        $componentType = ComponentType::query()
            ->where('code', $type)
            ->first(['id', 'code', 'name_en', 'name_ar']);

        if (! $componentType) {
            return ApiResponse::error('Hardware type not found', 404);
        }

        $compatibleWithIds = CompatibilityQueryFilter::parseIds($request->query('compatible_with'));
        $cursor = $request->query('cursor');
        $limit = (int) $request->query('limit', (string) SignedCursorPaginator::DEFAULT_LIMIT);
        $sort = (string) $request->query('sort', 'newest');

        $query = HardwareComponent::query()
            ->select(self::LIST_COLUMNS)
            ->where('hardware_components.type_id', $componentType->id);

        if ($compatibleWithIds !== []) {
            $this->compatibilityFilter->apply($query, $componentType->code, $compatibleWithIds);
        }

        [$sortColumn, $sortDirection] = match ($sort) {
            'oldest' => ['hardware_components.release_year', 'asc'],
            'name_asc' => ['hardware_components.display_name', 'asc'],
            'name_desc' => ['hardware_components.display_name', 'desc'],
            'completeness' => ['hardware_components.completeness_score', 'desc'],
            'msrp_asc' => ['hardware_components.msrp_usd_cents', 'asc'],
            'msrp_desc' => ['hardware_components.msrp_usd_cents', 'desc'],
            default => ['hardware_components.release_year', 'desc'],
        };

        $page = $this->paginator->paginate(
            query: $query,
            cursor: is_string($cursor) ? $cursor : null,
            limit: $limit,
            sortColumn: $sortColumn,
            sortDirection: $sortDirection,
            idColumn: 'hardware_components.id',
        );

        $items = $page['items']
            ->map(fn (HardwareComponent $item): array => $this->explorer->formatListItem($item, $componentType->code))
            ->values()
            ->all();

        return ApiResponse::success(
            data: $items,
            message: 'Compatible components retrieved successfully',
            meta: array_merge($page['meta'], [
                'type' => [
                    'id' => (int) $componentType->id,
                    'code' => $componentType->code,
                    'name_en' => $componentType->name_en,
                    'name_ar' => $componentType->name_ar,
                ],
                'compatible_with' => $compatibleWithIds,
            ]),
        );
    }

    public function check(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'component_ids' => ['required_without:components', 'array', 'min:1'],
            'component_ids.*' => ['integer', 'exists:hardware_components,id'],
            'components' => ['required_without:component_ids', 'array', 'min:1'],
            'components.*' => ['integer', 'exists:hardware_components,id'],
        ]);

        $rawIds = $validated['component_ids'] ?? $validated['components'] ?? [];
        $componentIds = array_values(array_map('intval', $rawIds));

        $result = $this->checker->check($componentIds);

        return ApiResponse::success(
            data: $result,
            message: 'Compatibility check completed successfully',
        );
    }
}

<?php

namespace App\Http\Controllers\Api\V1\Hardware;

use App\Http\Controllers\Controller;
use App\Modules\HardwareCatalog\Services\SignedCursorPaginator;
use App\Modules\Suitability\SoftwareCompatibilityService;
use App\Support\ApiResponse;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class SoftwareController extends Controller
{
    public function __construct(
        private readonly SoftwareCompatibilityService $softwareCompatibility,
    ) {}

    public function index(Request $request): JsonResponse
    {
        $kind = $request->query('kind');
        $search = $request->query('search');
        $cursor = $request->query('cursor');
        $limit = (int) $request->query('limit', (string) SignedCursorPaginator::DEFAULT_LIMIT);

        $result = $this->softwareCompatibility->listSoftware(
            kind: is_string($kind) ? $kind : null,
            search: is_string($search) ? $search : null,
            cursor: is_string($cursor) ? $cursor : null,
            limit: $limit,
        );

        return ApiResponse::success(
            data: $result['items'],
            message: 'Software catalog retrieved successfully',
            meta: $result['meta'],
        );
    }

    public function canIRun(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'component_ids' => ['required_without_all:components,laptop_configuration_id', 'array', 'min:1'],
            'component_ids.*' => ['integer', 'exists:hardware_components,id'],
            'components' => ['required_without_all:component_ids,laptop_configuration_id', 'array', 'min:1'],
            'components.*' => ['integer', 'exists:hardware_components,id'],
            'laptop_configuration_id' => ['required_without_all:component_ids,components', 'integer', 'exists:laptop_configurations,id'],
            'software_ids' => ['nullable', 'array'],
            'software_ids.*' => ['integer', 'exists:software_titles,id'],
            'tier' => ['nullable', 'string', 'in:minimum,recommended,high,ultra'],
            'locale' => ['nullable', 'string', 'in:en,ar'],
        ]);

        $rawIds = $validated['component_ids'] ?? $validated['components'] ?? [];
        $componentIds = array_values(array_map('intval', $rawIds));
        $laptopConfigId = isset($validated['laptop_configuration_id']) ? (int) $validated['laptop_configuration_id'] : null;
        $locale = (string) ($validated['locale'] ?? $request->header('Accept-Language', 'en'));
        $locale = str_starts_with(strtolower($locale), 'ar') ? 'ar' : 'en';

        try {
            $result = $this->softwareCompatibility->evaluate(
                componentIds: $componentIds,
                laptopConfigurationId: $laptopConfigId,
                softwareIds: $validated['software_ids'] ?? null,
                tier: $validated['tier'] ?? null,
                locale: $locale,
            );
        } catch (ModelNotFoundException) {
            return ApiResponse::error('Laptop configuration not found', 404);
        }

        return ApiResponse::success(
            data: $result,
            message: 'Software compatibility evaluated successfully',
        );
    }
}

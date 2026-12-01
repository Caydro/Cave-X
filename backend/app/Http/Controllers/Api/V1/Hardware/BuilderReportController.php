<?php

namespace App\Http\Controllers\Api\V1\Hardware;

use App\Http\Controllers\Controller;
use App\Modules\Reports\BuildReportGeneratorService;
use App\Modules\Reports\Models\UserBuild;
use App\Modules\Suitability\UpgradeAdvisorService;
use App\Support\ApiResponse;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

class BuilderReportController extends Controller
{
    public function __construct(
        private readonly BuildReportGeneratorService $reportGenerator,
        private readonly UpgradeAdvisorService $upgradeAdvisor,
    ) {}

    public function report(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'component_ids' => ['required_without_all:components,laptop_configuration_id', 'array', 'min:1'],
            'component_ids.*' => ['integer', 'exists:hardware_components,id'],
            'components' => ['required_without_all:component_ids,laptop_configuration_id', 'array', 'min:1'],
            'components.*' => ['integer', 'exists:hardware_components,id'],
            'laptop_configuration_id' => ['required_without_all:component_ids,components', 'integer', 'exists:laptop_configurations,id'],
            'workload_code' => ['nullable', 'string', 'exists:workload_profiles,code'],
            'locale' => ['nullable', 'string', 'in:en,ar'],
            'force_refresh' => ['nullable', 'boolean'],
        ]);

        $rawIds = $validated['component_ids'] ?? $validated['components'] ?? [];
        $componentIds = array_values(array_map('intval', $rawIds));
        $laptopConfigId = isset($validated['laptop_configuration_id']) ? (int) $validated['laptop_configuration_id'] : null;
        $locale = (string) ($validated['locale'] ?? $request->header('Accept-Language', 'en'));
        $locale = str_starts_with(strtolower($locale), 'ar') ? 'ar' : 'en';

        try {
            $report = $this->reportGenerator->generate(
                componentIds: $componentIds,
                locale: $locale,
                targetWorkloadCode: $validated['workload_code'] ?? null,
                forceRefresh: (bool) ($validated['force_refresh'] ?? false),
                laptopConfigurationId: $laptopConfigId,
            );
        } catch (ModelNotFoundException) {
            return ApiResponse::error('Laptop configuration not found', 404);
        }

        return ApiResponse::success(
            data: $report,
            message: 'Build report generated successfully',
        );
    }

    public function showByShareToken(Request $request, string $shareToken): JsonResponse
    {
        $build = UserBuild::query()
            ->with('items')
            ->where('share_token', $shareToken)
            ->first();

        if (! $build) {
            return ApiResponse::error('Shared build report not found', 404);
        }

        $user = $request->user('sanctum');
        if (! $build->is_public && (! $user || $user->id !== $build->user_id)) {
            return ApiResponse::error('Shared build report is private', 403);
        }

        $componentIds = $build->items->pluck('component_id')->map(fn ($id): int => (int) $id)->all();
        if ($componentIds === [] && $build->laptop_configuration_id === null) {
            return ApiResponse::error('Build has no components', 422);
        }

        $locale = (string) ($request->query('locale', $request->header('Accept-Language', 'en')));
        $locale = str_starts_with(strtolower($locale), 'ar') ? 'ar' : 'en';

        $report = $this->reportGenerator->generate(
            componentIds: $componentIds,
            locale: $locale,
            buildId: $build->id,
            laptopConfigurationId: $build->laptop_configuration_id,
        );

        $report['build'] = [
            'id' => $build->id,
            'name' => $build->name,
            'kind' => $build->kind,
            'laptop_configuration_id' => $build->laptop_configuration_id,
            'share_token' => $build->share_token,
            'is_public' => (bool) $build->is_public,
        ];

        return ApiResponse::success(
            data: $report,
            message: 'Shared build report retrieved successfully',
        );
    }

    public function export(Request $request, string $shareToken): Response|JsonResponse
    {
        $build = UserBuild::query()
            ->with('items')
            ->where('share_token', $shareToken)
            ->first();

        if (! $build) {
            return ApiResponse::error('Shared build report not found', 404);
        }

        $user = $request->user('sanctum');
        if (! $build->is_public && (! $user || $user->id !== $build->user_id)) {
            return ApiResponse::error('Shared build report is private', 403);
        }

        $componentIds = $build->items->pluck('component_id')->map(fn ($id): int => (int) $id)->all();
        if ($componentIds === [] && $build->laptop_configuration_id === null) {
            return ApiResponse::error('Build has no components', 422);
        }

        $locale = (string) ($request->query('locale', $request->header('Accept-Language', 'en')));
        $locale = str_starts_with(strtolower($locale), 'ar') ? 'ar' : 'en';

        $report = $this->reportGenerator->generate(
            componentIds: $componentIds,
            locale: $locale,
            buildId: $build->id,
            laptopConfigurationId: $build->laptop_configuration_id,
        );

        return response()
            ->view('reports.build_report_pdf', [
                'build' => $build,
                'report' => $report,
                'locale' => $locale,
                'isRtl' => $locale === 'ar',
            ])
            ->header('Content-Type', 'text/html; charset=UTF-8');
    }

    public function compare(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'build_a' => ['required', 'array', 'min:1'],
            'build_a.*' => ['integer', 'exists:hardware_components,id'],
            'build_b' => ['required', 'array', 'min:1'],
            'build_b.*' => ['integer', 'exists:hardware_components,id'],
            'workload_code' => ['nullable', 'string', 'exists:workload_profiles,code'],
            'locale' => ['nullable', 'string', 'in:en,ar'],
        ]);

        $locale = (string) ($validated['locale'] ?? $request->header('Accept-Language', 'en'));
        $locale = str_starts_with(strtolower($locale), 'ar') ? 'ar' : 'en';

        $comparison = $this->reportGenerator->compare(
            buildAIds: array_values(array_map('intval', $validated['build_a'])),
            buildBIds: array_values(array_map('intval', $validated['build_b'])),
            locale: $locale,
            workloadCode: $validated['workload_code'] ?? null,
        );

        return ApiResponse::success(
            data: $comparison,
            message: 'Build comparison completed successfully',
        );
    }

    public function upgrades(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'component_ids' => ['required_without:components', 'array', 'min:1'],
            'component_ids.*' => ['integer', 'exists:hardware_components,id'],
            'components' => ['required_without:component_ids', 'array', 'min:1'],
            'components.*' => ['integer', 'exists:hardware_components,id'],
            'workload_code' => ['nullable', 'string', 'exists:workload_profiles,code'],
            'budget_usd_cents' => ['nullable', 'integer', 'min:0'],
            'locale' => ['nullable', 'string', 'in:en,ar'],
            'limit' => ['nullable', 'integer', 'min:1', 'max:20'],
        ]);

        $rawIds = $validated['component_ids'] ?? $validated['components'] ?? [];
        $componentIds = array_values(array_map('intval', $rawIds));
        $locale = (string) ($validated['locale'] ?? $request->header('Accept-Language', 'en'));
        $locale = str_starts_with(strtolower($locale), 'ar') ? 'ar' : 'en';

        $result = $this->upgradeAdvisor->recommend(
            componentIds: $componentIds,
            workloadCode: $validated['workload_code'] ?? null,
            budgetUsdCents: isset($validated['budget_usd_cents']) ? (int) $validated['budget_usd_cents'] : null,
            locale: $locale,
            limit: (int) ($validated['limit'] ?? 5),
        );

        return ApiResponse::success(
            data: $result,
            message: 'Upgrade recommendations generated successfully',
        );
    }
}

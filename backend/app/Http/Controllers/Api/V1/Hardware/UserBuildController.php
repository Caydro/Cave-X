<?php

namespace App\Http\Controllers\Api\V1\Hardware;

use App\Http\Controllers\Controller;
use App\Modules\Reports\Models\UserBuild;
use App\Modules\Reports\Models\UserBuildItem;
use App\Support\ApiResponse;
use Illuminate\Foundation\Auth\Access\AuthorizesRequests;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class UserBuildController extends Controller
{
    use AuthorizesRequests;

    public function index(Request $request): JsonResponse
    {
        $builds = UserBuild::query()
            ->with(['items.component.type:id,code'])
            ->where('user_id', $request->user()->id)
            ->latest()
            ->get();

        return ApiResponse::success(
            data: $builds,
            message: 'User builds retrieved successfully',
        );
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:150'],
            'kind' => ['nullable', 'string', 'in:custom_desktop,my_pc,laptop'],
            'laptop_configuration_id' => ['nullable', 'integer', 'exists:laptop_configurations,id'],
            'is_public' => ['nullable', 'boolean'],
            'items' => ['required', 'array', 'min:1'],
            'items.*.slot' => ['required', 'string', 'max:30'],
            'items.*.component_id' => ['required', 'integer', 'exists:hardware_components,id'],
            'items.*.quantity' => ['nullable', 'integer', 'min:1', 'max:16'],
        ]);

        $build = DB::transaction(function () use ($request, $validated): UserBuild {
            $build = UserBuild::query()->create([
                'user_id' => $request->user()->id,
                'name' => $validated['name'],
                'kind' => $validated['kind'] ?? 'custom_desktop',
                'laptop_configuration_id' => $validated['laptop_configuration_id'] ?? null,
                'share_token' => Str::random(32),
                'is_public' => (bool) ($validated['is_public'] ?? false),
            ]);

            foreach ($validated['items'] as $item) {
                UserBuildItem::query()->create([
                    'build_id' => $build->id,
                    'slot' => $item['slot'],
                    'component_id' => (int) $item['component_id'],
                    'quantity' => (int) ($item['quantity'] ?? 1),
                ]);
            }

            return $build->load(['items.component.type:id,code']);
        });

        return ApiResponse::success(
            data: $build,
            message: 'Build created successfully',
            code: 201,
        );
    }

    public function show(UserBuild $build): JsonResponse
    {
        $this->authorize('view', $build);

        $build->load(['items.component.type:id,code']);

        return ApiResponse::success(
            data: $build,
            message: 'Build retrieved successfully',
        );
    }

    public function update(Request $request, UserBuild $build): JsonResponse
    {
        $this->authorize('update', $build);

        $validated = $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:150'],
            'kind' => ['sometimes', 'string', 'in:custom_desktop,my_pc,laptop'],
            'laptop_configuration_id' => ['nullable', 'integer', 'exists:laptop_configurations,id'],
            'is_public' => ['sometimes', 'boolean'],
            'regenerate_share_token' => ['sometimes', 'boolean'],
            'items' => ['sometimes', 'array', 'min:1'],
            'items.*.slot' => ['required_with:items', 'string', 'max:30'],
            'items.*.component_id' => ['required_with:items', 'integer', 'exists:hardware_components,id'],
            'items.*.quantity' => ['nullable', 'integer', 'min:1', 'max:16'],
        ]);

        DB::transaction(function () use ($build, $validated): void {
            $updates = [];
            if (array_key_exists('name', $validated)) {
                $updates['name'] = $validated['name'];
            }
            if (array_key_exists('kind', $validated)) {
                $updates['kind'] = $validated['kind'];
            }
            if (array_key_exists('laptop_configuration_id', $validated)) {
                $updates['laptop_configuration_id'] = $validated['laptop_configuration_id'];
            }
            if (array_key_exists('is_public', $validated)) {
                $updates['is_public'] = (bool) $validated['is_public'];
            }
            if (! empty($validated['regenerate_share_token']) || ! $build->share_token) {
                $updates['share_token'] = Str::random(32);
            }

            if ($updates !== []) {
                $build->update($updates);
            }

            if (array_key_exists('items', $validated)) {
                UserBuildItem::query()->where('build_id', $build->id)->delete();
                foreach ($validated['items'] as $item) {
                    UserBuildItem::query()->create([
                        'build_id' => $build->id,
                        'slot' => $item['slot'],
                        'component_id' => (int) $item['component_id'],
                        'quantity' => (int) ($item['quantity'] ?? 1),
                    ]);
                }
            }
        });

        $build->load(['items.component.type:id,code']);

        return ApiResponse::success(
            data: $build,
            message: 'Build updated successfully',
        );
    }

    public function destroy(UserBuild $build): JsonResponse
    {
        $this->authorize('delete', $build);

        $build->delete();

        return ApiResponse::success(
            data: null,
            message: 'Build deleted successfully',
        );
    }
}

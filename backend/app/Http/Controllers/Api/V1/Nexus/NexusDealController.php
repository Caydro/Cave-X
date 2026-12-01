<?php

namespace App\Http\Controllers\Api\V1\Nexus;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Nexus\CancelDealRequest;
use App\Http\Requests\Api\V1\Nexus\CompleteDealRequest;
use App\Http\Resources\Api\V1\Nexus\NexusDealResource;
use App\Models\NexusDeal;
use App\Services\Nexus\NexusDealService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use InvalidArgumentException;

class NexusDealController extends Controller
{
    public function __construct(
        private readonly NexusDealService $dealService
    ) {}

    public function show(NexusDeal $deal): JsonResponse
    {
        Gate::authorize('view', $deal);

        $loaded = $this->dealService->getDeal($deal);

        return ApiResponse::success(
            new NexusDealResource($loaded),
            'Deal retrieved successfully.'
        );
    }

    public function cancel(CancelDealRequest $request, NexusDeal $deal): JsonResponse
    {
        Gate::authorize('cancel', $deal);

        try {
            $cancelled = $this->dealService->cancelDeal(
                $deal,
                $request->user(),
                $request->validated('reason')
            );

            return ApiResponse::success(
                new NexusDealResource($cancelled),
                'Deal cancelled and listing returned to active.'
            );
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }

    public function arrived(Request $request, NexusDeal $deal): JsonResponse
    {
        Gate::authorize('view', $deal);

        try {
            $updated = $this->dealService->markArrived($deal, $request->user());

            return ApiResponse::success(
                new NexusDealResource($updated),
                'Arrival recorded successfully.'
            );
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }

    public function handshake(Request $request, NexusDeal $deal): JsonResponse
    {
        Gate::authorize('view', $deal);

        if ($request->user()->id !== $deal->buyer_id) {
            return ApiResponse::error('Only the buyer can generate a handshake code.', 403);
        }

        try {
            $result = $this->dealService->generateHandshake($deal, $request->user());

            return ApiResponse::success([
                'code' => $result['code'],
                'expires_at' => $result['expires_at'],
                'deal' => new NexusDealResource($result['deal']),
            ], 'Handshake code generated.');
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }

    public function complete(CompleteDealRequest $request, NexusDeal $deal): JsonResponse
    {
        Gate::authorize('view', $deal);

        if ($request->user()->id !== $deal->seller_id) {
            return ApiResponse::error('Only the seller can complete the deal.', 403);
        }

        try {
            $completed = $this->dealService->completeDeal(
                $deal,
                $request->user(),
                $request->validated('code')
            );

            return ApiResponse::success(
                new NexusDealResource($completed),
                'Deal completed and listing marked as sold.'
            );
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }
}

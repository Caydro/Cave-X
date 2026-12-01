<?php

namespace App\Http\Controllers\Api\V1\Nexus;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Nexus\StoreReportRequest;
use App\Http\Requests\Api\V1\Nexus\StoreReviewRequest;
use App\Http\Resources\Api\V1\Nexus\NexusListingResource;
use App\Http\Resources\Api\V1\Nexus\NexusReviewResource;
use App\Models\NexusDeal;
use App\Models\User;
use App\Services\Nexus\NexusTrustService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use InvalidArgumentException;

class NexusTrustController extends Controller
{
    public function __construct(
        private readonly NexusTrustService $trustService
    ) {}

    public function storeReview(StoreReviewRequest $request, NexusDeal $deal): JsonResponse
    {
        Gate::authorize('view', $deal);

        try {
            $review = $this->trustService->createReview(
                $deal,
                $request->user(),
                $request->validated()
            );

            return ApiResponse::success(
                new NexusReviewResource($review),
                'Review submitted successfully.',
                201
            );
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }

    public function userReviews(Request $request, User $user): JsonResponse
    {
        $result = $this->trustService->listUserReviews(
            $user,
            (int) $request->query('per_page', 15)
        );

        $paginator = $result['paginator'];

        return ApiResponse::success(
            NexusReviewResource::collection($paginator->items()),
            'Reviews retrieved successfully.',
            200,
            [
                'current_page' => $paginator->currentPage(),
                'last_page' => $paginator->lastPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
                'average_rating' => $result['average_rating'],
                'total_reviews' => $result['total_reviews'],
            ]
        );
    }

    public function showProfile(Request $request, User $user): JsonResponse
    {
        $profile = $this->trustService->getPublicProfile($user, $request->user('sanctum'));

        return ApiResponse::success([
            'id' => $profile['id'],
            'name' => $profile['name'],
            'joined_at' => $profile['joined_at'],
            'rating_avg' => $profile['rating_avg'],
            'reviews_count' => $profile['reviews_count'],
            'completed_deals_count' => $profile['completed_deals_count'],
            'active_listings_count' => $profile['active_listings_count'],
            'active_listings' => NexusListingResource::collection($profile['active_listings']),
            'is_blocked' => $profile['is_blocked'],
        ], 'Seller profile retrieved successfully.');
    }

    public function block(Request $request, User $user): JsonResponse
    {
        try {
            $this->trustService->blockUser($request->user(), $user);

            return ApiResponse::success(['blocked_user_id' => $user->id], 'User blocked successfully.');
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }

    public function unblock(Request $request, User $user): JsonResponse
    {
        $this->trustService->unblockUser($request->user(), $user);

        return ApiResponse::success(['unblocked_user_id' => $user->id], 'User unblocked successfully.');
    }

    public function storeReport(StoreReportRequest $request): JsonResponse
    {
        try {
            $result = $this->trustService->createReport($request->user(), $request->validated());

            return ApiResponse::success([
                'id' => $result['report']->id,
                'reportable_type' => $result['report']->reportable_type,
                'reportable_id' => $result['report']->reportable_id,
                'reason' => [
                    'value' => $result['report']->reason->value,
                    'label' => $result['report']->reason->label(),
                ],
                'status' => $result['report']->status,
                'listing_paused' => $result['listing_paused'],
            ], 'Report submitted successfully.', 201);
        } catch (InvalidArgumentException $e) {
            $code = $e->getCode() === 404 ? 404 : 422;

            return ApiResponse::error($e->getMessage(), $code);
        }
    }
}

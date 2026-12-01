<?php

namespace App\Http\Controllers\Api\V1\Nexus;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Nexus\StoreMeetupRequest;
use App\Http\Resources\Api\V1\Nexus\NexusMeetupResource;
use App\Http\Resources\Api\V1\Nexus\SafeMeetupSpotResource;
use App\Models\NexusDeal;
use App\Models\NexusMeetup;
use App\Services\Nexus\NexusMeetupService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use InvalidArgumentException;

class NexusMeetupController extends Controller
{
    public function __construct(
        private readonly NexusMeetupService $meetupService
    ) {}

    public function safeSpots(Request $request): JsonResponse
    {
        $spots = $this->meetupService->listSafeSpots(
            $request->query('type'),
            $request->query('search')
        );

        return ApiResponse::success(
            SafeMeetupSpotResource::collection($spots),
            'Safe meetup spots retrieved successfully.'
        );
    }

    public function store(StoreMeetupRequest $request, NexusDeal $deal): JsonResponse
    {
        Gate::authorize('view', $deal);

        try {
            $meetup = $this->meetupService->proposeMeetup(
                $deal,
                $request->user(),
                $request->validated()
            );

            return ApiResponse::success(
                new NexusMeetupResource($meetup),
                'Meetup proposed successfully.',
                201
            );
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }

    public function accept(Request $request, NexusMeetup $meetup): JsonResponse
    {
        Gate::authorize('respond', $meetup);

        try {
            $accepted = $this->meetupService->acceptMeetup($meetup, $request->user());

            return ApiResponse::success(
                new NexusMeetupResource($accepted),
                'Meetup accepted.'
            );
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }

    public function decline(Request $request, NexusMeetup $meetup): JsonResponse
    {
        Gate::authorize('respond', $meetup);

        try {
            $declined = $this->meetupService->declineMeetup($meetup, $request->user());

            return ApiResponse::success(
                new NexusMeetupResource($declined),
                'Meetup declined.'
            );
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }
}

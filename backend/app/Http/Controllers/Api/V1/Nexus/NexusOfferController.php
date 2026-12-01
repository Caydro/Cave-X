<?php

namespace App\Http\Controllers\Api\V1\Nexus;

use App\Exceptions\Nexus\ConflictException;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Nexus\StoreOfferRequest;
use App\Http\Resources\Api\V1\Nexus\NexusOfferResource;
use App\Models\NexusConversation;
use App\Models\NexusListing;
use App\Models\NexusOffer;
use App\Services\Nexus\NexusOfferService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use InvalidArgumentException;

class NexusOfferController extends Controller
{
    public function __construct(
        private readonly NexusOfferService $offerService
    ) {}

    public function indexForListing(NexusListing $listing): JsonResponse
    {
        Gate::authorize('viewOffers', $listing);

        $offers = $listing->offers()
            ->with(['buyer:id,name'])
            ->latest()
            ->get();

        return ApiResponse::success(
            NexusOfferResource::collection($offers),
            'Listing offers retrieved successfully.'
        );
    }

    public function myOffers(Request $request): JsonResponse
    {
        $offers = NexusOffer::query()
            ->with(['listing:id,title,slug,price,status'])
            ->where('buyer_id', $request->user()->id)
            ->latest()
            ->get();

        return ApiResponse::success(
            NexusOfferResource::collection($offers),
            'Your offers retrieved successfully.'
        );
    }

    public function store(StoreOfferRequest $request, NexusListing $listing): JsonResponse
    {
        try {
            $offer = $this->offerService->createOffer($listing, $request->user(), $request->validated());

            return ApiResponse::success(
                new NexusOfferResource($offer),
                'Offer submitted successfully.',
                201
            );
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }

    public function storeInConversation(StoreOfferRequest $request, NexusConversation $conversation): JsonResponse
    {
        Gate::authorize('view', $conversation);

        try {
            $offer = $this->offerService->createOffer(
                $conversation->listing,
                $request->user(),
                $request->validated(),
                $conversation
            );

            return ApiResponse::success(
                new NexusOfferResource($offer),
                'Offer submitted successfully.',
                201
            );
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }

    public function accept(Request $request, NexusOffer $offer): JsonResponse
    {
        Gate::authorize('respond', $offer);

        try {
            $updated = $this->offerService->acceptOffer($offer, $request->user());

            return ApiResponse::success(
                new NexusOfferResource($updated),
                'Offer accepted and listing reserved.'
            );
        } catch (ConflictException $e) {
            return ApiResponse::error($e->getMessage(), 409);
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }

    public function reject(NexusOffer $offer): JsonResponse
    {
        Gate::authorize('respond', $offer);

        try {
            $updated = $this->offerService->rejectOffer($offer);

            return ApiResponse::success(
                new NexusOfferResource($updated),
                'Offer rejected.'
            );
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }

    public function decline(NexusOffer $offer): JsonResponse
    {
        return $this->reject($offer);
    }

    public function counter(StoreOfferRequest $request, NexusOffer $offer): JsonResponse
    {
        Gate::authorize('respond', $offer);

        try {
            $counter = $this->offerService->counterOffer($offer, $request->user(), $request->validated());

            return ApiResponse::success(
                new NexusOfferResource($counter),
                'Counter-offer submitted.',
                201
            );
        } catch (ConflictException $e) {
            return ApiResponse::error($e->getMessage(), 409);
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }

    public function withdraw(NexusOffer $offer): JsonResponse
    {
        Gate::authorize('withdraw', $offer);

        try {
            $updated = $this->offerService->withdrawOffer($offer);

            return ApiResponse::success(
                new NexusOfferResource($updated),
                'Offer withdrawn.'
            );
        } catch (InvalidArgumentException $e) {
            return ApiResponse::error($e->getMessage(), 422);
        }
    }
}

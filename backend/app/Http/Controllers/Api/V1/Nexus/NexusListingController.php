<?php

namespace App\Http\Controllers\Api\V1\Nexus;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Nexus\StoreListingRequest;
use App\Http\Requests\Api\V1\Nexus\UpdateListingRequest;
use App\Http\Resources\Api\V1\Nexus\NexusListingResource;
use App\Models\NexusListing;
use App\Services\Nexus\NexusListingService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class NexusListingController extends Controller
{
    public function __construct(
        private readonly NexusListingService $listingService
    ) {}

    public function index(Request $request): JsonResponse
    {
        $paginator = $this->listingService->listPublic(
            $request->only(['category', 'condition', 'governorate', 'city', 'min_price', 'max_price', 'search', 'sort', 'per_page']),
            $request->user('sanctum')
        );

        return ApiResponse::success(
            NexusListingResource::collection($paginator->items()),
            'Listings retrieved successfully.',
            200,
            [
                'current_page' => $paginator->currentPage(),
                'last_page' => $paginator->lastPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
            ]
        );
    }

    public function show(Request $request, string $idOrSlug): JsonResponse
    {
        $listing = $this->listingService->findPublic($idOrSlug, $request->user('sanctum'));

        if (! $listing) {
            return ApiResponse::error('Listing not found.', 404);
        }

        return ApiResponse::success(new NexusListingResource($listing));
    }

    public function myListings(Request $request): JsonResponse
    {
        $paginator = NexusListing::query()
            ->with(['seller:id,name'])
            ->withCount('offers')
            ->where('user_id', $request->user()->id)
            ->latest()
            ->paginate(min((int) $request->input('per_page', 15), 50));

        return ApiResponse::success(
            NexusListingResource::collection($paginator->items()),
            'Your listings retrieved successfully.',
            200,
            [
                'current_page' => $paginator->currentPage(),
                'last_page' => $paginator->lastPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
            ]
        );
    }

    public function uploadImage(Request $request): JsonResponse
    {
        $request->validate([
            'image' => ['required', 'image', 'mimes:jpeg,png,jpg,webp', 'max:5120'],
        ]);

        $path = $request->file('image')->store('nexus/listings', 'public');
        $url = rtrim($request->getSchemeAndHttpHost(), '/').'/storage/'.$path;

        return ApiResponse::success(
            [
                'url' => $url,
                'path' => $path,
            ],
            'Image uploaded successfully.',
            201
        );
    }

    public function store(StoreListingRequest $request): JsonResponse
    {
        $listing = $this->listingService->create($request->user(), $request->validated());

        return ApiResponse::success(
            new NexusListingResource($listing),
            'Listing created successfully.',
            201
        );
    }

    public function update(UpdateListingRequest $request, NexusListing $listing): JsonResponse
    {
        Gate::authorize('update', $listing);

        $updated = $this->listingService->update($listing, $request->validated());

        return ApiResponse::success(
            new NexusListingResource($updated),
            'Listing updated successfully.'
        );
    }

    public function destroy(NexusListing $listing): JsonResponse
    {
        Gate::authorize('delete', $listing);

        $listing->delete();

        return ApiResponse::success(null, 'Listing deleted successfully.');
    }

    public function markAsSold(NexusListing $listing): JsonResponse
    {
        Gate::authorize('markAsSold', $listing);

        $updated = $this->listingService->markAsSold($listing);

        return ApiResponse::success(
            new NexusListingResource($updated),
            'Listing marked as sold.'
        );
    }

    public function toggleBookmark(Request $request, NexusListing $listing): JsonResponse
    {
        $bookmarked = $this->listingService->toggleBookmark($listing, $request->user());

        return ApiResponse::success(
            ['is_bookmarked' => $bookmarked],
            $bookmarked ? 'Listing bookmarked.' : 'Bookmark removed.'
        );
    }

    public function bookmarks(Request $request): JsonResponse
    {
        $paginator = NexusListing::query()
            ->with(['seller:id,name'])
            ->whereHas('bookmarks', fn ($q) => $q->where('user_id', $request->user()->id))
            ->latest()
            ->paginate(min((int) $request->input('per_page', 15), 50));

        $paginator->getCollection()->transform(function (NexusListing $listing) {
            $listing->setAttribute('is_bookmarked', true);

            return $listing;
        });

        return ApiResponse::success(
            NexusListingResource::collection($paginator->items()),
            'Bookmarked listings retrieved successfully.',
            200,
            [
                'current_page' => $paginator->currentPage(),
                'last_page' => $paginator->lastPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
            ]
        );
    }
}

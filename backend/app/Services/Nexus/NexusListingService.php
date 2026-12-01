<?php

namespace App\Services\Nexus;

use App\Enums\Nexus\ListingStatus;
use App\Models\NexusListing;
use App\Models\NexusListingBookmark;
use App\Models\User;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Support\Str;

class NexusListingService
{
    /**
     * @param  array<string, mixed>  $filters
     */
    public function listPublic(array $filters = [], ?User $viewer = null): LengthAwarePaginator
    {
        $query = NexusListing::query()
            ->with(['seller:id,name'])
            ->withCount('offers')
            ->where('status', ListingStatus::Active);

        if (! empty($filters['category'])) {
            $query->where('category', $filters['category']);
        }

        if (! empty($filters['condition'])) {
            $query->where('condition', $filters['condition']);
        }

        if (! empty($filters['governorate'])) {
            $query->where('governorate', $filters['governorate']);
        }

        if (! empty($filters['city'])) {
            $query->where('city', $filters['city']);
        }

        if (isset($filters['min_price'])) {
            $query->where('price', '>=', (float) $filters['min_price']);
        }

        if (isset($filters['max_price'])) {
            $query->where('price', '<=', (float) $filters['max_price']);
        }

        if (! empty($filters['search'])) {
            $term = '%'.$filters['search'].'%';
            $query->where(function ($q) use ($term) {
                $q->where('title', 'like', $term)
                    ->orWhere('description', 'like', $term);
            });
        }

        $sort = $filters['sort'] ?? 'latest';
        match ($sort) {
            'price_asc' => $query->orderBy('price', 'asc'),
            'price_desc' => $query->orderBy('price', 'desc'),
            'popular' => $query->orderByDesc('views_count'),
            default => $query->latest(),
        };

        $perPage = min((int) ($filters['per_page'] ?? 15), 50);
        $paginator = $query->paginate($perPage);

        if ($viewer) {
            $bookmarkedIds = NexusListingBookmark::query()
                ->where('user_id', $viewer->id)
                ->whereIn('listing_id', $paginator->pluck('id'))
                ->pluck('listing_id')
                ->flip();

            $paginator->getCollection()->transform(function (NexusListing $listing) use ($bookmarkedIds) {
                $listing->setAttribute('is_bookmarked', $bookmarkedIds->has($listing->id));

                return $listing;
            });
        }

        return $paginator;
    }

    public function findPublic(string $idOrSlug, ?User $viewer = null): ?NexusListing
    {
        $listing = NexusListing::query()
            ->with(['seller:id,name'])
            ->withCount('offers')
            ->where(function ($q) use ($idOrSlug) {
                if (is_numeric($idOrSlug)) {
                    $q->where('id', (int) $idOrSlug);
                } else {
                    $q->where('slug', $idOrSlug);
                }
            })
            ->first();

        if (! $listing) {
            return null;
        }

        $listing->increment('views_count');

        if ($viewer) {
            $isBookmarked = NexusListingBookmark::query()
                ->where('listing_id', $listing->id)
                ->where('user_id', $viewer->id)
                ->exists();
            $listing->setAttribute('is_bookmarked', $isBookmarked);
        }

        return $listing;
    }

    /**
     * @param  array<string, mixed>  $data
     */
    public function create(User $seller, array $data): NexusListing
    {
        $slug = $this->generateUniqueSlug($data['title']);

        return NexusListing::create([
            'user_id' => $seller->id,
            'title' => $data['title'],
            'slug' => $slug,
            'description' => $data['description'],
            'category' => $data['category'],
            'condition' => $data['condition'],
            'status' => $data['status'] ?? ListingStatus::Active->value,
            'price' => $data['price'],
            'is_negotiable' => $data['is_negotiable'] ?? true,
            'city' => $data['city'] ?? null,
            'governorate' => $data['governorate'] ?? null,
            'specs' => $data['specs'] ?? null,
            'images' => $data['images'] ?? null,
        ])->load('seller:id,name');
    }

    /**
     * @param  array<string, mixed>  $data
     */
    public function update(NexusListing $listing, array $data): NexusListing
    {
        $listing->update($data);

        return $listing->fresh(['seller:id,name']);
    }

    public function markAsSold(NexusListing $listing): NexusListing
    {
        $listing->update([
            'status' => ListingStatus::Sold,
            'sold_at' => now(),
        ]);

        return $listing->fresh(['seller:id,name']);
    }

    public function toggleBookmark(NexusListing $listing, User $user): bool
    {
        $existing = NexusListingBookmark::query()
            ->where('listing_id', $listing->id)
            ->where('user_id', $user->id)
            ->first();

        if ($existing) {
            $existing->delete();

            return false;
        }

        NexusListingBookmark::create([
            'listing_id' => $listing->id,
            'user_id' => $user->id,
        ]);

        return true;
    }

    private function generateUniqueSlug(string $title): string
    {
        $base = Str::slug($title);
        $slug = $base.'-'.Str::lower(Str::random(6));

        while (NexusListing::withTrashed()->where('slug', $slug)->exists()) {
            $slug = $base.'-'.Str::lower(Str::random(6));
        }

        return $slug;
    }
}

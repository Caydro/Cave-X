<?php

namespace App\Policies;

use App\Models\NexusListing;
use App\Models\User;

class NexusListingPolicy
{
    public function update(User $user, NexusListing $listing): bool
    {
        return $user->id === $listing->user_id;
    }

    public function delete(User $user, NexusListing $listing): bool
    {
        return $user->id === $listing->user_id;
    }

    public function markAsSold(User $user, NexusListing $listing): bool
    {
        return $user->id === $listing->user_id;
    }

    public function viewOffers(User $user, NexusListing $listing): bool
    {
        return $user->id === $listing->user_id;
    }
}

<?php

namespace App\Policies;

use App\Models\NexusOffer;
use App\Models\User;

class NexusOfferPolicy
{
    public function respond(User $user, NexusOffer $offer): bool
    {
        $sellerId = (int) $offer->listing->user_id;
        $buyerId = (int) $offer->buyer_id;

        if ($user->id !== $sellerId && $user->id !== $buyerId) {
            return false;
        }

        return $user->id !== $offer->proposerId();
    }

    public function withdraw(User $user, NexusOffer $offer): bool
    {
        return $user->id === $offer->proposerId();
    }
}

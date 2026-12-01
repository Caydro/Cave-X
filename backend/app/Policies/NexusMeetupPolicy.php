<?php

namespace App\Policies;

use App\Models\NexusDeal;
use App\Models\NexusMeetup;
use App\Models\User;

class NexusMeetupPolicy
{
    public function create(User $user, NexusDeal $deal): bool
    {
        return $deal->hasParticipant($user->id);
    }

    public function respond(User $user, NexusMeetup $meetup): bool
    {
        $deal = $meetup->deal;

        return $deal !== null
            && $deal->hasParticipant($user->id)
            && $meetup->proposed_by !== $user->id;
    }
}

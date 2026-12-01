<?php

namespace App\Policies;

use App\Models\NexusDeal;
use App\Models\User;

class NexusDealPolicy
{
    public function view(User $user, NexusDeal $deal): bool
    {
        return $deal->hasParticipant($user->id);
    }

    public function cancel(User $user, NexusDeal $deal): bool
    {
        return $deal->hasParticipant($user->id);
    }

    public function update(User $user, NexusDeal $deal): bool
    {
        return $deal->hasParticipant($user->id);
    }
}

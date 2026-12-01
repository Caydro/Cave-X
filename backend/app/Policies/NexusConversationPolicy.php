<?php

namespace App\Policies;

use App\Models\NexusConversation;
use App\Models\User;

class NexusConversationPolicy
{
    public function view(User $user, NexusConversation $conversation): bool
    {
        return $conversation->hasParticipant($user->id);
    }

    public function sendMessage(User $user, NexusConversation $conversation): bool
    {
        return $conversation->hasParticipant($user->id);
    }

    public function markRead(User $user, NexusConversation $conversation): bool
    {
        return $conversation->hasParticipant($user->id);
    }

    public function typing(User $user, NexusConversation $conversation): bool
    {
        return $conversation->hasParticipant($user->id);
    }
}

<?php

use App\Models\NexusConversation;
use App\Models\User;
use Illuminate\Support\Facades\Broadcast;

Broadcast::channel('nexus.conversation.{conversationId}', function (User $user, int $conversationId): bool {
    $conversation = NexusConversation::query()->find($conversationId);

    return $conversation?->hasParticipant($user->id) ?? false;
});

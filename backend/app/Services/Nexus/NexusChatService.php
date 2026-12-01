<?php

namespace App\Services\Nexus;

use App\Enums\Nexus\MessageType;
use App\Events\Nexus\MessageSent;
use App\Models\NexusConversation;
use App\Models\NexusListing;
use App\Models\NexusMessage;
use App\Models\User;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class NexusChatService
{
    public function __construct(
        private readonly NexusScamGuardService $scamGuard
    ) {}

    public function getOrCreateConversation(User $buyer, NexusListing $listing): NexusConversation
    {
        if ($listing->user_id === $buyer->id) {
            throw ValidationException::withMessages([
                'listing_id' => ['You cannot start a conversation on your own listing.'],
            ]);
        }

        $conversation = NexusConversation::query()->firstOrCreate([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'seller_id' => $listing->user_id,
        ]);

        return $conversation->load([
            'listing:id,user_id,title,slug,price,status,images',
            'buyer:id,name',
            'seller:id,name',
            'lastMessage.sender:id,name',
        ]);
    }

    public function listConversations(User $user, ?string $role = null, int $perPage = 20): LengthAwarePaginator
    {
        $query = NexusConversation::query()
            ->with([
                'listing:id,user_id,title,slug,price,status,images',
                'buyer:id,name',
                'seller:id,name',
                'lastMessage.sender:id,name',
            ]);

        if ($role === 'buying') {
            $query->where('buyer_id', $user->id);
        } elseif ($role === 'selling') {
            $query->where('seller_id', $user->id);
        } else {
            $query->where(function ($q) use ($user): void {
                $q->where('buyer_id', $user->id)
                    ->orWhere('seller_id', $user->id);
            });
        }

        return $query
            ->orderByDesc('last_message_at')
            ->orderByDesc('id')
            ->paginate(max(1, min($perPage, 50)));
    }

    /**
     * @return array{total: int, buying: int, selling: int}
     */
    public function getUnreadCounts(User $user): array
    {
        $buying = (int) NexusConversation::query()
            ->where('buyer_id', $user->id)
            ->sum('buyer_unread_count');

        $selling = (int) NexusConversation::query()
            ->where('seller_id', $user->id)
            ->sum('seller_unread_count');

        return [
            'total' => $buying + $selling,
            'buying' => $buying,
            'selling' => $selling,
        ];
    }

    /**
     * Cursor-paginated messages for a conversation.
     *
     * @return array{messages: Collection<int, NexusMessage>, meta: array<string, mixed>}
     */
    public function getMessages(
        NexusConversation $conversation,
        ?int $beforeId = null,
        ?int $afterId = null,
        int $limit = 30
    ): array {
        $limit = max(1, min($limit, 100));

        $query = $conversation->messages()->with('sender:id,name');

        if ($afterId !== null) {
            $rows = $query
                ->where('id', '>', $afterId)
                ->orderBy('id', 'asc')
                ->limit($limit + 1)
                ->get();

            $hasMore = $rows->count() > $limit;
            $messages = $rows->take($limit)->values();
        } else {
            if ($beforeId !== null) {
                $query->where('id', '<', $beforeId);
            }

            $rows = $query
                ->orderBy('id', 'desc')
                ->limit($limit + 1)
                ->get();

            $hasMore = $rows->count() > $limit;
            $messages = $rows->take($limit)->reverse()->values();
        }

        return [
            'messages' => $messages,
            'meta' => [
                'limit' => $limit,
                'has_more' => $hasMore,
                'oldest_id' => $messages->first()?->id,
                'newest_id' => $messages->last()?->id,
            ],
        ];
    }

    /**
     * Send a message idempotently using client_uuid per conversation.
     *
     * @param  array{client_uuid: string, type?: string, body?: ?string, metadata?: ?array<string, mixed>}  $data
     * @return array{message: NexusMessage, created: bool}
     */
    public function sendMessage(NexusConversation $conversation, User $sender, array $data): array
    {
        $existing = NexusMessage::query()
            ->where('conversation_id', $conversation->id)
            ->where('client_uuid', $data['client_uuid'])
            ->with('sender:id,name')
            ->first();

        if ($existing) {
            return [
                'message' => $existing,
                'created' => false,
            ];
        }

        $type = isset($data['type']) ? MessageType::from($data['type']) : MessageType::Text;
        $body = $data['body'] ?? null;

        try {
            $message = DB::transaction(function () use ($conversation, $sender, $data, $type, $body): NexusMessage {
                $flags = $this->scamGuard->inspect($conversation, $body, $type);

                $message = NexusMessage::create([
                    'conversation_id' => $conversation->id,
                    'sender_id' => $sender->id,
                    'client_uuid' => $data['client_uuid'],
                    'type' => $type,
                    'body' => $body,
                    'metadata' => $data['metadata'] ?? null,
                    'flags' => $flags !== [] ? $flags : null,
                ]);

                $unreadColumn = $sender->id === $conversation->buyer_id
                    ? 'seller_unread_count'
                    : 'buyer_unread_count';

                NexusConversation::query()
                    ->where('id', $conversation->id)
                    ->update([
                        'last_message_id' => $message->id,
                        'last_message_at' => $message->created_at,
                        $unreadColumn => DB::raw("{$unreadColumn} + 1"),
                    ]);

                return $message->load('sender:id,name');
            });
        } catch (UniqueConstraintViolationException) {
            $existing = NexusMessage::query()
                ->where('conversation_id', $conversation->id)
                ->where('client_uuid', $data['client_uuid'])
                ->with('sender:id,name')
                ->firstOrFail();

            return [
                'message' => $existing,
                'created' => false,
            ];
        }

        MessageSent::dispatch($message);

        return [
            'message' => $message,
            'created' => true,
        ];
    }

    public function markAsRead(NexusConversation $conversation, User $user): NexusConversation
    {
        DB::transaction(function () use ($conversation, $user): void {
            $now = now();

            $conversation->messages()
                ->where('sender_id', '!=', $user->id)
                ->whereNull('read_at')
                ->update(['read_at' => $now]);

            if ($user->id === $conversation->buyer_id) {
                $conversation->update([
                    'buyer_last_read_at' => $now,
                    'buyer_unread_count' => 0,
                ]);
            } else {
                $conversation->update([
                    'seller_last_read_at' => $now,
                    'seller_unread_count' => 0,
                ]);
            }
        });

        return $conversation->fresh([
            'listing:id,user_id,title,slug,price,status,images',
            'buyer:id,name',
            'seller:id,name',
            'lastMessage.sender:id,name',
        ]);
    }
}

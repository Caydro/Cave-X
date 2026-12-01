<?php

namespace App\Services\Nexus;

use App\Enums\Nexus\DealStatus;
use App\Enums\Nexus\ListingStatus;
use App\Enums\Nexus\MeetupStatus;
use App\Enums\Nexus\MessageType;
use App\Models\NexusConversation;
use App\Models\NexusDeal;
use App\Models\NexusListing;
use App\Models\NexusMeetup;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use InvalidArgumentException;

class NexusDealService
{
    private const HANDSHAKE_MAX_ATTEMPTS = 5;

    private const HANDSHAKE_TTL_MINUTES = 30;

    public function __construct(
        private readonly NexusDealStateMachine $stateMachine,
        private readonly NexusChatService $chatService
    ) {}

    public function getDeal(NexusDeal $deal): NexusDeal
    {
        return $deal->load([
            'listing:id,user_id,title,slug,price,status',
            'buyer:id,name',
            'seller:id,name',
            'offer',
            'activeMeetup.safeSpot',
        ]);
    }

    public function cancelDeal(NexusDeal $deal, User $actor, ?string $reason = null): NexusDeal
    {
        $updatedDeal = DB::transaction(function () use ($deal, $actor, $reason): NexusDeal {
            $lockedListing = NexusListing::query()
                ->whereKey($deal->listing_id)
                ->lockForUpdate()
                ->firstOrFail();

            $lockedDeal = NexusDeal::query()
                ->whereKey($deal->id)
                ->lockForUpdate()
                ->firstOrFail();

            $updated = $this->stateMachine->transition($lockedDeal, DealStatus::Cancelled, [
                'cancelled_by' => $actor->id,
                'cancel_reason' => $reason,
            ]);

            if ($lockedListing->status === ListingStatus::Reserved) {
                $lockedListing->update([
                    'status' => ListingStatus::Active,
                ]);
            }

            return $updated;
        });

        $conversation = $deal->offer?->conversation_id
            ? NexusConversation::find($deal->offer->conversation_id)
            : NexusConversation::query()
                ->where('listing_id', $deal->listing_id)
                ->where('buyer_id', $deal->buyer_id)
                ->where('seller_id', $deal->seller_id)
                ->first();

        if ($conversation) {
            $body = $reason
                ? "Deal cancelled: {$reason}"
                : 'Deal cancelled. Listing is active again.';

            $this->chatService->sendMessage($conversation, $actor, [
                'client_uuid' => (string) Str::uuid(),
                'type' => MessageType::System->value,
                'body' => $body,
                'metadata' => [
                    'deal_id' => $updatedDeal->id,
                    'status' => DealStatus::Cancelled->value,
                    'cancelled_by' => $actor->id,
                    'cancel_reason' => $reason,
                ],
            ]);
        }

        return $this->getDeal($updatedDeal);
    }

    public function markArrived(NexusDeal $deal, User $actor): NexusDeal
    {
        $updatedDeal = DB::transaction(function () use ($deal, $actor): NexusDeal {
            $lockedDeal = NexusDeal::query()
                ->whereKey($deal->id)
                ->lockForUpdate()
                ->firstOrFail();

            if (! in_array($lockedDeal->status, [DealStatus::MeetupConfirmed, DealStatus::Met], true)) {
                throw new InvalidArgumentException('Arrival can only be marked for confirmed meetups.');
            }

            $meetup = NexusMeetup::query()
                ->where('deal_id', $lockedDeal->id)
                ->where('status', MeetupStatus::Accepted->value)
                ->lockForUpdate()
                ->latest('id')
                ->first();

            if (! $meetup) {
                throw new InvalidArgumentException('No accepted meetup found for this deal.');
            }

            $now = now();

            if ($actor->id === $lockedDeal->buyer_id && $meetup->buyer_arrived_at === null) {
                $meetup->update(['buyer_arrived_at' => $now]);
            } elseif ($actor->id === $lockedDeal->seller_id && $meetup->seller_arrived_at === null) {
                $meetup->update(['seller_arrived_at' => $now]);
            }

            $meetup->refresh();

            if (
                $meetup->buyer_arrived_at !== null
                && $meetup->seller_arrived_at !== null
                && $lockedDeal->status === DealStatus::MeetupConfirmed
            ) {
                $lockedDeal = $this->stateMachine->transition($lockedDeal, DealStatus::Met);
            }

            return $lockedDeal;
        });

        return $this->getDeal($updatedDeal);
    }

    /**
     * @return array{code: string, expires_at: string, deal: NexusDeal}
     */
    public function generateHandshake(NexusDeal $deal, User $buyer): array
    {
        if ($buyer->id !== $deal->buyer_id) {
            throw new InvalidArgumentException('Only the buyer can generate a handshake code.');
        }

        if (! in_array($deal->status, [DealStatus::MeetupConfirmed, DealStatus::Met], true)) {
            throw new InvalidArgumentException('Handshake code can only be generated for a confirmed meetup.');
        }

        $code = str_pad((string) random_int(0, 9999), 4, '0', STR_PAD_LEFT);
        $expiresAt = now()->addMinutes(self::HANDSHAKE_TTL_MINUTES);

        $deal->update([
            'handshake_code_hash' => Hash::make($code),
            'handshake_expires_at' => $expiresAt,
            'handshake_attempts' => 0,
        ]);

        return [
            'code' => $code,
            'expires_at' => $expiresAt->toIso8601String(),
            'deal' => $this->getDeal($deal->refresh()),
        ];
    }

    public function completeDeal(NexusDeal $deal, User $seller, string $code): NexusDeal
    {
        if ($seller->id !== $deal->seller_id) {
            throw new InvalidArgumentException('Only the seller can complete the deal.');
        }

        $result = DB::transaction(function () use ($deal, $code): array {
            $lockedDeal = NexusDeal::query()
                ->whereKey($deal->id)
                ->lockForUpdate()
                ->firstOrFail();

            if (! in_array($lockedDeal->status, [DealStatus::MeetupConfirmed, DealStatus::Met], true)) {
                return [
                    'error' => "Deal cannot be completed from '{$lockedDeal->status->value}' status.",
                ];
            }

            if ($lockedDeal->handshake_code_hash === null) {
                return [
                    'error' => 'No active handshake code found. Ask the buyer to generate one.',
                ];
            }

            if ($lockedDeal->handshake_attempts >= self::HANDSHAKE_MAX_ATTEMPTS) {
                return [
                    'error' => 'Handshake locked after 5 failed attempts. Buyer must generate a new code.',
                ];
            }

            if ($lockedDeal->handshake_expires_at === null || $lockedDeal->handshake_expires_at->isPast()) {
                return [
                    'error' => 'Handshake code has expired. Buyer must generate a new code.',
                ];
            }

            if (! Hash::check($code, $lockedDeal->handshake_code_hash)) {
                $attempts = $lockedDeal->handshake_attempts + 1;
                $lockedDeal->update(['handshake_attempts' => $attempts]);

                $remaining = max(0, self::HANDSHAKE_MAX_ATTEMPTS - $attempts);
                $message = $remaining === 0
                    ? 'Invalid handshake code. Handshake is now locked after 5 failed attempts.'
                    : "Invalid handshake code. {$remaining} attempt(s) remaining.";

                return ['error' => $message];
            }

            $lockedListing = NexusListing::query()
                ->whereKey($lockedDeal->listing_id)
                ->lockForUpdate()
                ->firstOrFail();

            $now = now();

            $updated = $this->stateMachine->transition($lockedDeal, DealStatus::Completed, [
                'completed_at' => $now,
                'handshake_code_hash' => null,
            ]);

            $lockedListing->update([
                'status' => ListingStatus::Sold,
                'sold_at' => $now,
            ]);

            return ['deal' => $updated];
        });

        if (isset($result['error'])) {
            throw new InvalidArgumentException($result['error']);
        }

        $completedDeal = $result['deal'];

        $conversation = $deal->offer?->conversation_id
            ? NexusConversation::find($deal->offer->conversation_id)
            : NexusConversation::query()
                ->where('listing_id', $deal->listing_id)
                ->where('buyer_id', $deal->buyer_id)
                ->where('seller_id', $deal->seller_id)
                ->first();

        if ($conversation) {
            $this->chatService->sendMessage($conversation, $seller, [
                'client_uuid' => (string) Str::uuid(),
                'type' => MessageType::System->value,
                'body' => 'Deal completed! Listing marked as sold.',
                'metadata' => [
                    'deal_id' => $completedDeal->id,
                    'status' => DealStatus::Completed->value,
                ],
            ]);
        }

        return $this->getDeal($completedDeal);
    }
}

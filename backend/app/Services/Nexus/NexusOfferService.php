<?php

namespace App\Services\Nexus;

use App\Enums\Nexus\DealStatus;
use App\Enums\Nexus\ListingStatus;
use App\Enums\Nexus\MessageType;
use App\Enums\Nexus\OfferStatus;
use App\Exceptions\Nexus\ConflictException;
use App\Models\NexusConversation;
use App\Models\NexusDeal;
use App\Models\NexusListing;
use App\Models\NexusOffer;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use InvalidArgumentException;

class NexusOfferService
{
    public function __construct(
        private readonly NexusChatService $chatService
    ) {}

    /**
     * @param  array<string, mixed>  $data
     */
    public function createOffer(
        NexusListing $listing,
        User $buyer,
        array $data,
        ?NexusConversation $conversation = null
    ): NexusOffer {
        if ($listing->user_id === $buyer->id) {
            throw new InvalidArgumentException('You cannot make an offer on your own listing.');
        }

        if ($listing->status !== ListingStatus::Active) {
            throw new InvalidArgumentException('Offers can only be made on active listings.');
        }

        $offer = NexusOffer::create([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'conversation_id' => $conversation?->id,
            'offered_by' => $buyer->id,
            'amount' => $data['amount'],
            'message' => $data['message'] ?? null,
            'status' => OfferStatus::Pending,
        ]);

        if ($conversation !== null) {
            $this->postOfferMessage($conversation, $buyer, $offer, $data['message'] ?? null);
        }

        return $offer->load(['buyer:id,name', 'listing:id,title,slug,price,status']);
    }

    public function acceptOffer(NexusOffer $offer, ?User $actor = null): NexusOffer
    {
        ['offer' => $acceptedOffer, 'deal' => $deal, 'listing' => $listing] = DB::transaction(function () use ($offer): array {
            $listing = NexusListing::query()
                ->whereKey($offer->listing_id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($listing->status !== ListingStatus::Active) {
                throw new ConflictException('Listing is no longer active and cannot accept offers.');
            }

            $lockedOffer = NexusOffer::query()
                ->whereKey($offer->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($lockedOffer->status !== OfferStatus::Pending) {
                throw new InvalidArgumentException('Only pending offers can be accepted.');
            }

            $now = now();

            $lockedOffer->update([
                'status' => OfferStatus::Accepted,
                'responded_at' => $now,
            ]);

            NexusOffer::query()
                ->where('listing_id', $lockedOffer->listing_id)
                ->where('id', '!=', $lockedOffer->id)
                ->where('status', OfferStatus::Pending)
                ->update([
                    'status' => OfferStatus::Rejected,
                    'responded_at' => $now,
                ]);

            $listing->update([
                'status' => ListingStatus::Reserved,
            ]);

            $deal = NexusDeal::create([
                'listing_id' => $listing->id,
                'buyer_id' => $lockedOffer->buyer_id,
                'seller_id' => $listing->user_id,
                'offer_id' => $lockedOffer->id,
                'agreed_price' => $lockedOffer->amount,
                'status' => DealStatus::OfferAccepted,
            ]);

            return [
                'offer' => $lockedOffer,
                'deal' => $deal,
                'listing' => $listing,
            ];
        });

        $conversation = $acceptedOffer->conversation_id
            ? NexusConversation::find($acceptedOffer->conversation_id)
            : NexusConversation::query()
                ->where('listing_id', $listing->id)
                ->where('buyer_id', $acceptedOffer->buyer_id)
                ->where('seller_id', $listing->user_id)
                ->first();

        if ($conversation) {
            $sender = $actor ?? $listing->seller;
            $this->chatService->sendMessage($conversation, $sender, [
                'client_uuid' => (string) Str::uuid(),
                'type' => MessageType::System->value,
                'body' => "Offer of {$acceptedOffer->amount} accepted. Listing is now reserved.",
                'metadata' => [
                    'deal_id' => $deal->id,
                    'offer_id' => $acceptedOffer->id,
                    'agreed_price' => (float) $acceptedOffer->amount,
                    'status' => DealStatus::OfferAccepted->value,
                ],
            ]);
        }

        return $acceptedOffer->fresh(['buyer:id,name', 'listing:id,title,slug,price,status', 'deal']);
    }

    public function rejectOffer(NexusOffer $offer): NexusOffer
    {
        if ($offer->status !== OfferStatus::Pending) {
            throw new InvalidArgumentException('Only pending offers can be rejected.');
        }

        $offer->update([
            'status' => OfferStatus::Rejected,
            'responded_at' => now(),
        ]);

        return $offer->fresh(['buyer:id,name', 'listing:id,title,slug,price,status']);
    }

    /**
     * @param  array<string, mixed>  $data
     */
    public function counterOffer(NexusOffer $offer, User $actor, array $data): NexusOffer
    {
        if ($offer->status !== OfferStatus::Pending) {
            throw new InvalidArgumentException('Only pending offers can be countered.');
        }

        ['counter' => $counter, 'conversation' => $conversation] = DB::transaction(function () use ($offer, $actor, $data): array {
            $listing = NexusListing::query()
                ->whereKey($offer->listing_id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($listing->status !== ListingStatus::Active) {
                throw new ConflictException('Listing is no longer active and cannot be countered.');
            }

            $lockedOffer = NexusOffer::query()
                ->whereKey($offer->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($lockedOffer->status !== OfferStatus::Pending) {
                throw new InvalidArgumentException('Only pending offers can be countered.');
            }

            $lockedOffer->update([
                'status' => OfferStatus::Rejected,
                'responded_at' => now(),
            ]);

            $conversation = $lockedOffer->conversation_id
                ? NexusConversation::findOrFail($lockedOffer->conversation_id)
                : NexusConversation::query()->firstOrCreate([
                    'listing_id' => $listing->id,
                    'buyer_id' => $lockedOffer->buyer_id,
                    'seller_id' => $listing->user_id,
                ]);

            $counter = NexusOffer::create([
                'listing_id' => $listing->id,
                'buyer_id' => $lockedOffer->buyer_id,
                'conversation_id' => $conversation->id,
                'parent_offer_id' => $lockedOffer->id,
                'offered_by' => $actor->id,
                'amount' => $data['amount'],
                'message' => $data['message'] ?? null,
                'status' => OfferStatus::Pending,
            ]);

            return [
                'counter' => $counter,
                'conversation' => $conversation,
            ];
        });

        $this->postOfferMessage($conversation, $actor, $counter, $data['message'] ?? null);

        return $counter->load(['buyer:id,name', 'listing:id,title,slug,price,status']);
    }

    public function withdrawOffer(NexusOffer $offer): NexusOffer
    {
        if ($offer->status !== OfferStatus::Pending) {
            throw new InvalidArgumentException('Only pending offers can be withdrawn.');
        }

        $offer->update([
            'status' => OfferStatus::Withdrawn,
            'responded_at' => now(),
        ]);

        return $offer->fresh(['buyer:id,name', 'listing:id,title,slug,price,status']);
    }

    private function postOfferMessage(
        NexusConversation $conversation,
        User $sender,
        NexusOffer $offer,
        ?string $note
    ): void {
        $body = $note ?: "Offer: {$offer->amount}";

        $this->chatService->sendMessage($conversation, $sender, [
            'client_uuid' => (string) Str::uuid(),
            'type' => MessageType::Offer->value,
            'body' => $body,
            'metadata' => [
                'offer_id' => $offer->id,
                'parent_offer_id' => $offer->parent_offer_id,
                'offered_by' => $offer->proposerId(),
                'amount' => (float) $offer->amount,
                'status' => $offer->status->value,
            ],
        ]);
    }
}

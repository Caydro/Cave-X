<?php

namespace App\Services\Nexus;

use App\Enums\Nexus\DealStatus;
use App\Enums\Nexus\MeetupStatus;
use App\Enums\Nexus\MessageType;
use App\Models\NexusConversation;
use App\Models\NexusDeal;
use App\Models\NexusMeetup;
use App\Models\SafeMeetupSpot;
use App\Models\User;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use InvalidArgumentException;

class NexusMeetupService
{
    public function __construct(
        private readonly NexusDealStateMachine $stateMachine,
        private readonly NexusChatService $chatService
    ) {}

    /**
     * @return Collection<int, SafeMeetupSpot>
     */
    public function listSafeSpots(?string $type = null, ?string $search = null): Collection
    {
        $query = SafeMeetupSpot::query()
            ->where('is_active', true)
            ->orderBy('name');

        if ($type !== null && $type !== '') {
            $query->where('type', $type);
        }

        if ($search !== null && $search !== '') {
            $query->where(function ($q) use ($search): void {
                $q->where('name', 'like', "%{$search}%")
                    ->orWhere('address', 'like', "%{$search}%");
            });
        }

        return $query->get();
    }

    /**
     * @param  array<string, mixed>  $data
     */
    public function proposeMeetup(NexusDeal $deal, User $actor, array $data): NexusMeetup
    {
        $meetup = DB::transaction(function () use ($deal, $actor, $data): NexusMeetup {
            $lockedDeal = NexusDeal::query()
                ->whereKey($deal->id)
                ->lockForUpdate()
                ->firstOrFail();

            if (! $this->stateMachine->canTransition($lockedDeal->status, DealStatus::MeetupProposed)) {
                throw new InvalidArgumentException(
                    "Cannot propose a meetup when deal is in '{$lockedDeal->status->value}' status."
                );
            }

            $spot = isset($data['safe_spot_id'])
                ? SafeMeetupSpot::query()->where('is_active', true)->find($data['safe_spot_id'])
                : null;

            if (isset($data['safe_spot_id']) && ! $spot) {
                throw new InvalidArgumentException('Selected safe meetup spot is not available.');
            }

            NexusMeetup::query()
                ->where('deal_id', $lockedDeal->id)
                ->whereIn('status', [MeetupStatus::Proposed->value, MeetupStatus::Accepted->value])
                ->update(['status' => MeetupStatus::Replaced->value]);

            $created = NexusMeetup::create([
                'deal_id' => $lockedDeal->id,
                'proposed_by' => $actor->id,
                'safe_spot_id' => $spot?->id,
                'place_name' => $data['place_name'] ?? $spot->name,
                'address' => $data['address'] ?? $spot->address,
                'lat' => $data['lat'] ?? $spot->lat,
                'lng' => $data['lng'] ?? $spot->lng,
                'scheduled_at' => $data['scheduled_at'],
                'note' => $data['note'] ?? null,
                'status' => MeetupStatus::Proposed,
            ]);

            $this->stateMachine->transition($lockedDeal, DealStatus::MeetupProposed);

            return $created;
        });

        $this->postMeetupChatMessage(
            $deal,
            $actor,
            MessageType::LocationProposal,
            "Proposed meetup at {$meetup->place_name}",
            [
                'meetup_id' => $meetup->id,
                'deal_id' => $deal->id,
                'safe_spot_id' => $meetup->safe_spot_id,
                'place_name' => $meetup->place_name,
                'address' => $meetup->address,
                'lat' => (float) $meetup->lat,
                'lng' => (float) $meetup->lng,
                'scheduled_at' => $meetup->scheduled_at?->toIso8601String(),
                'note' => $meetup->note,
                'status' => MeetupStatus::Proposed->value,
            ]
        );

        return $meetup->load(['safeSpot', 'proposer:id,name']);
    }

    public function acceptMeetup(NexusMeetup $meetup, User $actor): NexusMeetup
    {
        $updated = DB::transaction(function () use ($meetup): NexusMeetup {
            $lockedMeetup = NexusMeetup::query()
                ->whereKey($meetup->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($lockedMeetup->status !== MeetupStatus::Proposed) {
                throw new InvalidArgumentException('Only proposed meetups can be accepted.');
            }

            $lockedDeal = NexusDeal::query()
                ->whereKey($lockedMeetup->deal_id)
                ->lockForUpdate()
                ->firstOrFail();

            $this->stateMachine->transition($lockedDeal, DealStatus::MeetupConfirmed);

            $lockedMeetup->update([
                'status' => MeetupStatus::Accepted,
            ]);

            return $lockedMeetup->refresh();
        });

        $this->postMeetupChatMessage(
            $meetup->deal,
            $actor,
            MessageType::System,
            "Meetup confirmed at {$updated->place_name}.",
            [
                'meetup_id' => $updated->id,
                'deal_id' => $updated->deal_id,
                'status' => MeetupStatus::Accepted->value,
            ]
        );

        return $updated->load(['safeSpot', 'proposer:id,name']);
    }

    public function declineMeetup(NexusMeetup $meetup, User $actor): NexusMeetup
    {
        $updated = DB::transaction(function () use ($meetup): NexusMeetup {
            $lockedMeetup = NexusMeetup::query()
                ->whereKey($meetup->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($lockedMeetup->status !== MeetupStatus::Proposed) {
                throw new InvalidArgumentException('Only proposed meetups can be declined.');
            }

            $lockedMeetup->update([
                'status' => MeetupStatus::Declined,
            ]);

            return $lockedMeetup->refresh();
        });

        $this->postMeetupChatMessage(
            $meetup->deal,
            $actor,
            MessageType::System,
            "Meetup proposal at {$updated->place_name} was declined.",
            [
                'meetup_id' => $updated->id,
                'deal_id' => $updated->deal_id,
                'status' => MeetupStatus::Declined->value,
            ]
        );

        return $updated->load(['safeSpot', 'proposer:id,name']);
    }

    /**
     * @param  array<string, mixed>  $metadata
     */
    private function postMeetupChatMessage(
        NexusDeal $deal,
        User $actor,
        MessageType $type,
        string $body,
        array $metadata
    ): void {
        $conversation = $deal->offer?->conversation_id
            ? NexusConversation::find($deal->offer->conversation_id)
            : NexusConversation::query()
                ->where('listing_id', $deal->listing_id)
                ->where('buyer_id', $deal->buyer_id)
                ->where('seller_id', $deal->seller_id)
                ->first();

        if (! $conversation) {
            return;
        }

        $this->chatService->sendMessage($conversation, $actor, [
            'client_uuid' => (string) Str::uuid(),
            'type' => $type->value,
            'body' => $body,
            'metadata' => $metadata,
        ]);
    }
}

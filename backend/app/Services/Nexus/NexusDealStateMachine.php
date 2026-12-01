<?php

namespace App\Services\Nexus;

use App\Enums\Nexus\DealStatus;
use App\Models\NexusDeal;
use InvalidArgumentException;

class NexusDealStateMachine
{
    /**
     * @var array<string, list<DealStatus>>
     */
    private const TRANSITIONS = [
        DealStatus::Negotiating->value => [
            DealStatus::OfferAccepted,
            DealStatus::Cancelled,
            DealStatus::Expired,
        ],
        DealStatus::OfferAccepted->value => [
            DealStatus::MeetupProposed,
            DealStatus::Cancelled,
            DealStatus::Expired,
            DealStatus::Disputed,
        ],
        DealStatus::MeetupProposed->value => [
            DealStatus::MeetupConfirmed,
            DealStatus::MeetupProposed,
            DealStatus::Cancelled,
            DealStatus::Expired,
            DealStatus::Disputed,
        ],
        DealStatus::MeetupConfirmed->value => [
            DealStatus::Met,
            DealStatus::Completed,
            DealStatus::MeetupProposed,
            DealStatus::Cancelled,
            DealStatus::Expired,
            DealStatus::Disputed,
        ],
        DealStatus::Met->value => [
            DealStatus::Completed,
            DealStatus::Disputed,
            DealStatus::Cancelled,
        ],
        DealStatus::Disputed->value => [
            DealStatus::Completed,
            DealStatus::Cancelled,
            DealStatus::Expired,
        ],
        DealStatus::Completed->value => [],
        DealStatus::Cancelled->value => [],
        DealStatus::Expired->value => [],
    ];

    public function canTransition(DealStatus $from, DealStatus $to): bool
    {
        return in_array($to, $this->allowedTransitions($from), true);
    }

    /**
     * @return list<DealStatus>
     */
    public function allowedTransitions(DealStatus $from): array
    {
        return self::TRANSITIONS[$from->value] ?? [];
    }

    /**
     * @param  array<string, mixed>  $attributes
     */
    public function transition(NexusDeal $deal, DealStatus $to, array $attributes = []): NexusDeal
    {
        $from = $deal->status;

        if (! $this->canTransition($from, $to)) {
            throw new InvalidArgumentException(
                "Invalid deal state transition from '{$from->value}' to '{$to->value}'."
            );
        }

        $deal->update([
            ...$attributes,
            'status' => $to,
        ]);

        return $deal->refresh();
    }
}

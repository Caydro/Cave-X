<?php

namespace App\Enums\Nexus;

enum DealStatus: string
{
    case Negotiating = 'negotiating';
    case OfferAccepted = 'offer_accepted';
    case MeetupProposed = 'meetup_proposed';
    case MeetupConfirmed = 'meetup_confirmed';
    case Met = 'met';
    case Completed = 'completed';
    case Cancelled = 'cancelled';
    case Expired = 'expired';
    case Disputed = 'disputed';

    public function label(): string
    {
        return match ($this) {
            self::Negotiating => 'Negotiating',
            self::OfferAccepted => 'Offer Accepted',
            self::MeetupProposed => 'Meetup Proposed',
            self::MeetupConfirmed => 'Meetup Confirmed',
            self::Met => 'Met',
            self::Completed => 'Completed',
            self::Cancelled => 'Cancelled',
            self::Expired => 'Expired',
            self::Disputed => 'Disputed',
        };
    }

    public function isTerminal(): bool
    {
        return in_array($this, [
            self::Completed,
            self::Cancelled,
            self::Expired,
        ], true);
    }
}

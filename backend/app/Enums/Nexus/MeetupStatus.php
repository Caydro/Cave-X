<?php

namespace App\Enums\Nexus;

enum MeetupStatus: string
{
    case Proposed = 'proposed';
    case Accepted = 'accepted';
    case Declined = 'declined';
    case Replaced = 'replaced';
    case Cancelled = 'cancelled';

    public function label(): string
    {
        return match ($this) {
            self::Proposed => 'Proposed',
            self::Accepted => 'Accepted',
            self::Declined => 'Declined',
            self::Replaced => 'Replaced',
            self::Cancelled => 'Cancelled',
        };
    }
}

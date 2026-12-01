<?php

namespace App\Enums\Nexus;

enum ListingCondition: string
{
    case New = 'new';
    case LikeNew = 'like_new';
    case Used = 'used';
    case ForParts = 'for_parts';

    public function label(): string
    {
        return match ($this) {
            self::New => 'Brand New (Sealed)',
            self::LikeNew => 'Like New (Open Box)',
            self::Used => 'Used (Good Condition)',
            self::ForParts => 'For Parts / Not Working',
        };
    }
}

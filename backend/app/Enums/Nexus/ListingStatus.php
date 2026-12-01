<?php

namespace App\Enums\Nexus;

enum ListingStatus: string
{
    case Draft = 'draft';
    case Active = 'active';
    case Reserved = 'reserved';
    case Sold = 'sold';
    case Paused = 'paused';
    case Archived = 'archived';

    public function label(): string
    {
        return match ($this) {
            self::Draft => 'Draft',
            self::Active => 'Active',
            self::Reserved => 'Reserved',
            self::Sold => 'Sold',
            self::Paused => 'Paused',
            self::Archived => 'Archived',
        };
    }
}

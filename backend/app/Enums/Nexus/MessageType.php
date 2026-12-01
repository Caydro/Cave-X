<?php

namespace App\Enums\Nexus;

enum MessageType: string
{
    case Text = 'text';
    case Image = 'image';
    case Offer = 'offer';
    case LocationProposal = 'location_proposal';
    case System = 'system';

    public function label(): string
    {
        return match ($this) {
            self::Text => 'Text',
            self::Image => 'Image',
            self::Offer => 'Offer',
            self::LocationProposal => 'Location Proposal',
            self::System => 'System',
        };
    }
}

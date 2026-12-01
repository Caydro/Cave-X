<?php

namespace App\Enums\Nexus;

enum ReportReason: string
{
    case Scam = 'scam';
    case FakeItem = 'fake_item';
    case ProhibitedItem = 'prohibited_item';
    case Harassment = 'harassment';
    case Other = 'other';

    public function label(): string
    {
        return match ($this) {
            self::Scam => 'Scam',
            self::FakeItem => 'Fake Item',
            self::ProhibitedItem => 'Prohibited Item',
            self::Harassment => 'Harassment',
            self::Other => 'Other',
        };
    }
}

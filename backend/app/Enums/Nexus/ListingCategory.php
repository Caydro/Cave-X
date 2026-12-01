<?php

namespace App\Enums\Nexus;

enum ListingCategory: string
{
    case Gpu = 'gpu';
    case Cpu = 'cpu';
    case Motherboard = 'motherboard';
    case Ram = 'ram';
    case Storage = 'storage';
    case Psu = 'psu';
    case Case = 'case';
    case Cooling = 'cooling';
    case Monitor = 'monitor';
    case Peripheral = 'peripheral';
    case FullRig = 'full_rig';
    case Other = 'other';

    public function label(): string
    {
        return match ($this) {
            self::Gpu => 'Graphics Card (GPU)',
            self::Cpu => 'Processor (CPU)',
            self::Motherboard => 'Motherboard',
            self::Ram => 'Memory (RAM)',
            self::Storage => 'Storage (SSD/HDD)',
            self::Psu => 'Power Supply (PSU)',
            self::Case => 'PC Case',
            self::Cooling => 'Cooling',
            self::Monitor => 'Monitor',
            self::Peripheral => 'Peripherals',
            self::FullRig => 'Full Gaming Rig',
            self::Other => 'Other',
        };
    }
}

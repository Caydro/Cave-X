<?php

namespace App\Filament\Resources\HardwareCatalog\HardwareComponents\Pages;

use App\Filament\Resources\HardwareCatalog\HardwareComponents\HardwareComponentResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class ListHardwareComponents extends ListRecords
{
    protected static string $resource = HardwareComponentResource::class;

    protected function getHeaderActions(): array
    {
        return [
            CreateAction::make(),
        ];
    }
}

<?php

namespace App\Filament\Resources\HardwareCatalog\ArchitectureFactors\Pages;

use App\Filament\Resources\HardwareCatalog\ArchitectureFactors\ArchitectureFactorResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class ListArchitectureFactors extends ListRecords
{
    protected static string $resource = ArchitectureFactorResource::class;

    protected function getHeaderActions(): array
    {
        return [
            CreateAction::make(),
        ];
    }
}

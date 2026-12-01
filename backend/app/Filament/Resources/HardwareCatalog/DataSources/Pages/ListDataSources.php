<?php

namespace App\Filament\Resources\HardwareCatalog\DataSources\Pages;

use App\Filament\Resources\HardwareCatalog\DataSources\DataSourceResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class ListDataSources extends ListRecords
{
    protected static string $resource = DataSourceResource::class;

    protected function getHeaderActions(): array
    {
        return [
            CreateAction::make(),
        ];
    }
}

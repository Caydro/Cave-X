<?php

namespace App\Filament\Resources\HardwareCatalog\DataSources\Pages;

use App\Filament\Resources\HardwareCatalog\DataSources\DataSourceResource;
use Filament\Actions\DeleteAction;
use Filament\Resources\Pages\EditRecord;

class EditDataSource extends EditRecord
{
    protected static string $resource = DataSourceResource::class;

    protected function getHeaderActions(): array
    {
        return [
            DeleteAction::make(),
        ];
    }
}

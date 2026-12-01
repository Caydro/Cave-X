<?php

namespace App\Filament\Resources\HardwareCatalog\DataSources\Pages;

use App\Filament\Resources\HardwareCatalog\DataSources\DataSourceResource;
use Filament\Resources\Pages\CreateRecord;

class CreateDataSource extends CreateRecord
{
    protected static string $resource = DataSourceResource::class;
}

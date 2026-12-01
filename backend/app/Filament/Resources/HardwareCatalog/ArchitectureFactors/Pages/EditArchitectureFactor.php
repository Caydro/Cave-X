<?php

namespace App\Filament\Resources\HardwareCatalog\ArchitectureFactors\Pages;

use App\Filament\Resources\HardwareCatalog\ArchitectureFactors\ArchitectureFactorResource;
use Filament\Actions\DeleteAction;
use Filament\Resources\Pages\EditRecord;

class EditArchitectureFactor extends EditRecord
{
    protected static string $resource = ArchitectureFactorResource::class;

    protected function getHeaderActions(): array
    {
        return [
            DeleteAction::make(),
        ];
    }
}

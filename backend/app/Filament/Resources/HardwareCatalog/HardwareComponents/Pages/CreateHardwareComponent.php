<?php

namespace App\Filament\Resources\HardwareCatalog\HardwareComponents\Pages;

use App\Filament\Resources\HardwareCatalog\HardwareComponents\HardwareComponentResource;
use App\Filament\Resources\HardwareCatalog\HardwareComponents\Schemas\HardwareComponentForm;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use Filament\Resources\Pages\CreateRecord;

class CreateHardwareComponent extends CreateRecord
{
    protected static string $resource = HardwareComponentResource::class;

    protected function afterCreate(): void
    {
        if ($this->record instanceof HardwareComponent) {
            HardwareComponentForm::syncTypedSpec($this->record, $this->data ?? []);
        }
    }
}

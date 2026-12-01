<?php

namespace App\Filament\Resources\HardwareCatalog\HardwareComponents\Pages;

use App\Filament\Resources\HardwareCatalog\HardwareComponents\HardwareComponentResource;
use App\Filament\Resources\HardwareCatalog\HardwareComponents\Schemas\HardwareComponentForm;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use Filament\Actions\DeleteAction;
use Filament\Actions\ForceDeleteAction;
use Filament\Actions\RestoreAction;
use Filament\Resources\Pages\EditRecord;

class EditHardwareComponent extends EditRecord
{
    protected static string $resource = HardwareComponentResource::class;

    protected function getHeaderActions(): array
    {
        return [
            DeleteAction::make(),
            ForceDeleteAction::make(),
            RestoreAction::make(),
        ];
    }

    protected function mutateFormDataBeforeFill(array $data): array
    {
        if ($this->record instanceof HardwareComponent) {
            $typeCode = $this->record->resolveTypeCode();
            $spec = $this->record->resolveTypedSpec();
            if ($typeCode && $spec) {
                $data['typed_spec'][$typeCode] = $spec->toArray();
            }
        }

        return $data;
    }

    protected function afterSave(): void
    {
        if ($this->record instanceof HardwareComponent) {
            HardwareComponentForm::syncTypedSpec($this->record, $this->data ?? []);
        }
    }
}

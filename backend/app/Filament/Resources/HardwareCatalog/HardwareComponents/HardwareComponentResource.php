<?php

namespace App\Filament\Resources\HardwareCatalog\HardwareComponents;

use App\Filament\Resources\HardwareCatalog\HardwareComponents\Pages\CreateHardwareComponent;
use App\Filament\Resources\HardwareCatalog\HardwareComponents\Pages\EditHardwareComponent;
use App\Filament\Resources\HardwareCatalog\HardwareComponents\Pages\ListHardwareComponents;
use App\Filament\Resources\HardwareCatalog\HardwareComponents\Schemas\HardwareComponentForm;
use App\Filament\Resources\HardwareCatalog\HardwareComponents\Tables\HardwareComponentsTable;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\SoftDeletingScope;
use UnitEnum;

class HardwareComponentResource extends Resource
{
    protected static ?string $model = HardwareComponent::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCpuChip;

    protected static string|UnitEnum|null $navigationGroup = 'Hardware Catalog';

    protected static ?int $navigationSort = 10;

    public static function form(Schema $schema): Schema
    {
        return HardwareComponentForm::configure($schema);
    }

    public static function table(Table $table): Table
    {
        return HardwareComponentsTable::configure($table);
    }

    public static function getRelations(): array
    {
        return [];
    }

    public static function getPages(): array
    {
        return [
            'index' => ListHardwareComponents::route('/'),
            'create' => CreateHardwareComponent::route('/create'),
            'edit' => EditHardwareComponent::route('/{record}/edit'),
        ];
    }

    public static function getRecordRouteBindingEloquentQuery(): Builder
    {
        return parent::getRecordRouteBindingEloquentQuery()
            ->withoutGlobalScopes([
                SoftDeletingScope::class,
            ]);
    }
}

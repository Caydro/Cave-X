<?php

namespace App\Filament\Resources\HardwareCatalog\Manufacturers;

use App\Filament\Resources\HardwareCatalog\Manufacturers\Pages\CreateManufacturer;
use App\Filament\Resources\HardwareCatalog\Manufacturers\Pages\EditManufacturer;
use App\Filament\Resources\HardwareCatalog\Manufacturers\Pages\ListManufacturers;
use App\Filament\Resources\HardwareCatalog\Manufacturers\Schemas\ManufacturerForm;
use App\Filament\Resources\HardwareCatalog\Manufacturers\Tables\ManufacturersTable;
use App\Modules\HardwareCatalog\Models\Manufacturer;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Table;
use UnitEnum;

class ManufacturerResource extends Resource
{
    protected static ?string $model = Manufacturer::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBuildingOffice2;

    protected static string|UnitEnum|null $navigationGroup = 'Hardware Catalog';

    protected static ?int $navigationSort = 20;

    public static function form(Schema $schema): Schema
    {
        return ManufacturerForm::configure($schema);
    }

    public static function table(Table $table): Table
    {
        return ManufacturersTable::configure($table);
    }

    public static function getRelations(): array
    {
        return [];
    }

    public static function getPages(): array
    {
        return [
            'index' => ListManufacturers::route('/'),
            'create' => CreateManufacturer::route('/create'),
            'edit' => EditManufacturer::route('/{record}/edit'),
        ];
    }
}

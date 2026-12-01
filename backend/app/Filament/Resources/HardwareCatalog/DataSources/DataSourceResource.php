<?php

namespace App\Filament\Resources\HardwareCatalog\DataSources;

use App\Filament\Resources\HardwareCatalog\DataSources\Pages\CreateDataSource;
use App\Filament\Resources\HardwareCatalog\DataSources\Pages\EditDataSource;
use App\Filament\Resources\HardwareCatalog\DataSources\Pages\ListDataSources;
use App\Filament\Resources\HardwareCatalog\DataSources\Schemas\DataSourceForm;
use App\Filament\Resources\HardwareCatalog\DataSources\Tables\DataSourcesTable;
use App\Modules\HardwareCatalog\Models\DataSource;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Table;
use UnitEnum;

class DataSourceResource extends Resource
{
    protected static ?string $model = DataSource::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedGlobeAlt;

    protected static string|UnitEnum|null $navigationGroup = 'Hardware Catalog';

    protected static ?int $navigationSort = 30;

    public static function form(Schema $schema): Schema
    {
        return DataSourceForm::configure($schema);
    }

    public static function table(Table $table): Table
    {
        return DataSourcesTable::configure($table);
    }

    public static function getRelations(): array
    {
        return [];
    }

    public static function getPages(): array
    {
        return [
            'index' => ListDataSources::route('/'),
            'create' => CreateDataSource::route('/create'),
            'edit' => EditDataSource::route('/{record}/edit'),
        ];
    }
}

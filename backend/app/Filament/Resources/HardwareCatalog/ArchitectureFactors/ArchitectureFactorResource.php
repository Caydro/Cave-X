<?php

namespace App\Filament\Resources\HardwareCatalog\ArchitectureFactors;

use App\Filament\Resources\HardwareCatalog\ArchitectureFactors\Pages\CreateArchitectureFactor;
use App\Filament\Resources\HardwareCatalog\ArchitectureFactors\Pages\EditArchitectureFactor;
use App\Filament\Resources\HardwareCatalog\ArchitectureFactors\Pages\ListArchitectureFactors;
use App\Filament\Resources\HardwareCatalog\ArchitectureFactors\Schemas\ArchitectureFactorForm;
use App\Filament\Resources\HardwareCatalog\ArchitectureFactors\Tables\ArchitectureFactorsTable;
use App\Modules\Scoring\Models\ArchitectureFactor;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Table;
use UnitEnum;

class ArchitectureFactorResource extends Resource
{
    protected static ?string $model = ArchitectureFactor::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCpuChip;

    protected static string|UnitEnum|null $navigationGroup = 'Hardware Catalog';

    protected static ?int $navigationSort = 35;

    public static function form(Schema $schema): Schema
    {
        return ArchitectureFactorForm::configure($schema);
    }

    public static function table(Table $table): Table
    {
        return ArchitectureFactorsTable::configure($table);
    }

    public static function getRelations(): array
    {
        return [];
    }

    public static function getPages(): array
    {
        return [
            'index' => ListArchitectureFactors::route('/'),
            'create' => CreateArchitectureFactor::route('/create'),
            'edit' => EditArchitectureFactor::route('/{record}/edit'),
        ];
    }
}

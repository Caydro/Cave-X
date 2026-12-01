<?php

namespace App\Filament\Resources\HardwareCatalog\DataSources\Schemas;

use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Schemas\Schema;

class DataSourceForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                TextInput::make('name')
                    ->required()
                    ->maxLength(120),
                Select::make('type')
                    ->required()
                    ->options([
                        'official' => 'Official',
                        'community' => 'Community',
                        'csv_import' => 'CSV Import',
                        'api' => 'API',
                        'manual' => 'Manual',
                    ])
                    ->default('manual'),
                TextInput::make('url')
                    ->url()
                    ->maxLength(255),
                Textarea::make('license_note')
                    ->columnSpanFull()
                    ->maxLength(1000),
            ]);
    }
}

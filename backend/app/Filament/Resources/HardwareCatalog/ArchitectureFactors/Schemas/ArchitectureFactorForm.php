<?php

namespace App\Filament\Resources\HardwareCatalog\ArchitectureFactors\Schemas;

use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Schemas\Schema;

class ArchitectureFactorForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                Select::make('type_code')
                    ->label('Component Type')
                    ->options([
                        'cpu' => 'CPU',
                        'gpu' => 'GPU',
                    ])
                    ->required(),
                TextInput::make('architecture')
                    ->required()
                    ->maxLength(120),
                TextInput::make('ipc_or_efficiency_factor')
                    ->label('IPC / Efficiency Factor')
                    ->numeric()
                    ->step(0.001)
                    ->minValue(0.100)
                    ->maxValue(10.000)
                    ->default(1.000)
                    ->required(),
                Textarea::make('notes')
                    ->maxLength(255)
                    ->columnSpanFull(),
            ]);
    }
}

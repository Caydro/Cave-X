<?php

namespace App\Filament\Resources\HardwareCatalog\Manufacturers\Schemas;

use Filament\Forms\Components\TextInput;
use Filament\Schemas\Components\Utilities\Set;
use Filament\Schemas\Schema;
use Illuminate\Support\Str;

class ManufacturerForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                TextInput::make('name')
                    ->required()
                    ->maxLength(120)
                    ->live(onBlur: true)
                    ->afterStateUpdated(function (Set $set, ?string $state, ?string $old): void {
                        if (filled($state) && blank($old)) {
                            $set('slug', Str::slug($state));
                        }
                    }),
                TextInput::make('slug')
                    ->required()
                    ->maxLength(120)
                    ->unique(ignoreRecord: true),
                TextInput::make('website')
                    ->url()
                    ->maxLength(255),
                TextInput::make('logo_path')
                    ->label('Logo Path / URL')
                    ->maxLength(255),
            ]);
    }
}

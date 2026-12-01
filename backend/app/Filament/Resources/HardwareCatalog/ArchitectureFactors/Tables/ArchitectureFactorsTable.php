<?php

namespace App\Filament\Resources\HardwareCatalog\ArchitectureFactors\Tables;

use Filament\Actions\BulkActionGroup;
use Filament\Actions\DeleteBulkAction;
use Filament\Actions\EditAction;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;

class ArchitectureFactorsTable
{
    public static function configure(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('type_code')
                    ->label('Type')
                    ->badge()
                    ->formatStateUsing(fn (string $state): string => strtoupper($state))
                    ->searchable()
                    ->sortable(),
                TextColumn::make('architecture')
                    ->searchable()
                    ->sortable(),
                TextColumn::make('ipc_or_efficiency_factor')
                    ->label('Factor')
                    ->numeric(decimalPlaces: 3)
                    ->sortable(),
                TextColumn::make('notes')
                    ->limit(60)
                    ->toggleable(),
                TextColumn::make('updated_at')
                    ->dateTime()
                    ->sortable()
                    ->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                SelectFilter::make('type_code')
                    ->label('Type')
                    ->options([
                        'cpu' => 'CPU',
                        'gpu' => 'GPU',
                    ]),
            ])
            ->recordActions([
                EditAction::make(),
            ])
            ->toolbarActions([
                BulkActionGroup::make([
                    DeleteBulkAction::make(),
                ]),
            ]);
    }
}

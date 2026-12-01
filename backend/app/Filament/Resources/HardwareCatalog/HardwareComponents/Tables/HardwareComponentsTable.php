<?php

namespace App\Filament\Resources\HardwareCatalog\HardwareComponents\Tables;

use Filament\Actions\BulkAction;
use Filament\Actions\BulkActionGroup;
use Filament\Actions\DeleteBulkAction;
use Filament\Actions\EditAction;
use Filament\Actions\ForceDeleteBulkAction;
use Filament\Actions\RestoreBulkAction;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TrashedFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Collection;

class HardwareComponentsTable
{
    public static function configure(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('display_name')
                    ->label('Name')
                    ->searchable(['display_name', 'model', 'slug'])
                    ->sortable(),
                TextColumn::make('type.name_en')
                    ->label('Type')
                    ->badge()
                    ->sortable(),
                TextColumn::make('manufacturer.name')
                    ->label('Manufacturer')
                    ->searchable()
                    ->sortable(),
                TextColumn::make('data_status')
                    ->label('Status')
                    ->badge()
                    ->color(fn (string $state): string => match ($state) {
                        'verified' => 'success',
                        'needs_review' => 'warning',
                        'deprecated' => 'danger',
                        default => 'gray',
                    })
                    ->sortable(),
                TextColumn::make('completeness_score')
                    ->label('Completeness')
                    ->numeric()
                    ->suffix('%')
                    ->sortable(),
                TextColumn::make('release_year')
                    ->label('Year')
                    ->sortable()
                    ->toggleable(),
                TextColumn::make('updated_at')
                    ->dateTime()
                    ->sortable()
                    ->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                SelectFilter::make('type_id')
                    ->label('Type')
                    ->relationship('type', 'name_en'),
                SelectFilter::make('manufacturer_id')
                    ->label('Manufacturer')
                    ->relationship('manufacturer', 'name')
                    ->searchable()
                    ->preload(),
                SelectFilter::make('data_status')
                    ->label('Status')
                    ->options([
                        'draft' => 'Draft',
                        'verified' => 'Verified',
                        'needs_review' => 'Needs Review',
                        'deprecated' => 'Deprecated',
                    ]),
                TrashedFilter::make(),
            ])
            ->recordActions([
                EditAction::make(),
            ])
            ->toolbarActions([
                BulkActionGroup::make([
                    BulkAction::make('verify')
                        ->label('Verify')
                        ->icon(Heroicon::OutlinedCheckBadge)
                        ->color('success')
                        ->requiresConfirmation()
                        ->action(function (Collection $records): void {
                            $records->each->update([
                                'data_status' => 'verified',
                                'verified_at' => now(),
                            ]);
                        })
                        ->deselectRecordsAfterCompletion(),
                    BulkAction::make('mark_needs_review')
                        ->label('Mark Needs Review')
                        ->icon(Heroicon::OutlinedExclamationTriangle)
                        ->color('warning')
                        ->requiresConfirmation()
                        ->action(function (Collection $records): void {
                            $records->each->update([
                                'data_status' => 'needs_review',
                            ]);
                        })
                        ->deselectRecordsAfterCompletion(),
                    DeleteBulkAction::make(),
                    ForceDeleteBulkAction::make(),
                    RestoreBulkAction::make(),
                ]),
            ]);
    }
}

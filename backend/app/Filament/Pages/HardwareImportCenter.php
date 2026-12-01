<?php

namespace App\Filament\Pages;

use App\Modules\HardwareCatalog\Import\CsvTemplateService;
use App\Modules\HardwareCatalog\Import\HardwareCsvImporter;
use App\Modules\HardwareCatalog\Import\ProcessHardwareImportJob;
use App\Modules\HardwareCatalog\Models\DataSource;
use App\Modules\HardwareCatalog\Models\ImportBatch;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\ActionGroup;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Concerns\InteractsWithTable;
use Filament\Tables\Contracts\HasTable;
use Filament\Tables\Table;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;
use UnitEnum;

class HardwareImportCenter extends Page implements HasTable
{
    use InteractsWithTable;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedArrowUpTray;

    protected static string|UnitEnum|null $navigationGroup = 'Hardware Catalog';

    protected static ?int $navigationSort = 40;

    protected static ?string $title = 'Hardware Import Center';

    protected string $view = 'filament.pages.hardware-import-center';

    /**
     * @var array<string, mixed>|null
     */
    public ?array $data = [];

    /**
     * @var array<string, mixed>|null
     */
    public ?array $dryRunResult = null;

    public function mount(): void
    {
        $this->form->fill([
            'type_code' => 'cpu',
            'source_id' => DataSource::query()->value('id'),
        ]);
    }

    public function form(Schema $schema): Schema
    {
        return $schema
            ->components([
                Section::make('CSV Import')
                    ->columns(2)
                    ->schema([
                        Select::make('type_code')
                            ->label('Component Type (T1)')
                            ->options(
                                collect(CsvTemplateService::T1_TYPES)
                                    ->mapWithKeys(fn (string $type): array => [$type => strtoupper($type)])
                                    ->all()
                            )
                            ->required(),
                        Select::make('source_id')
                            ->label('Data Source')
                            ->options(fn (): array => DataSource::query()->orderBy('name')->pluck('name', 'id')->all())
                            ->searchable()
                            ->required(),
                        FileUpload::make('csv_file')
                            ->label('CSV File')
                            ->disk('local')
                            ->directory('imports/uploads')
                            ->acceptedFileTypes(['text/csv', 'text/plain', 'application/csv', '.csv'])
                            ->required()
                            ->columnSpanFull(),
                    ]),
            ])
            ->statePath('data');
    }

    protected function getHeaderActions(): array
    {
        $templateActions = array_map(
            fn (string $type): Action => Action::make("template_{$type}")
                ->label(strtoupper($type).' Template')
                ->icon(Heroicon::OutlinedDocumentArrowDown)
                ->action(fn (CsvTemplateService $templates): StreamedResponse => $templates->downloadResponse($type)),
            CsvTemplateService::T1_TYPES
        );

        return [
            ActionGroup::make($templateActions)
                ->label('Download CSV Template')
                ->icon(Heroicon::OutlinedArrowDownTray)
                ->button(),
        ];
    }

    public function downloadTemplate(string $typeCode, CsvTemplateService $templates): StreamedResponse
    {
        return $templates->downloadResponse($typeCode);
    }

    public function runDryRun(HardwareCsvImporter $importer): void
    {
        $state = $this->form->getState();
        $filePath = $this->resolveUploadedFilePath($state['csv_file'] ?? null);

        if (! $filePath || ! is_file($filePath)) {
            Notification::make()
                ->title('Uploaded CSV file could not be found.')
                ->danger()
                ->send();

            return;
        }

        $result = $importer->import(
            filePath: $filePath,
            typeCode: (string) $state['type_code'],
            sourceId: (int) $state['source_id'],
            dryRun: true,
        );

        $this->dryRunResult = [
            'total_rows' => $result->totalRows,
            'inserted' => $result->inserted,
            'updated' => $result->updated,
            'skipped' => $result->skipped,
            'failed' => $result->failed,
            'error_report_path' => $result->errorReportPath,
            'errors' => array_slice($result->errors, 0, 20),
        ];

        Notification::make()
            ->title("Dry run complete: {$result->inserted} insert, {$result->updated} update, {$result->skipped} skip, {$result->failed} failed.")
            ->color($result->failed > 0 ? 'warning' : 'success')
            ->send();
    }

    public function downloadDryRunErrors(): ?StreamedResponse
    {
        $path = $this->dryRunResult['error_report_path'] ?? null;
        if (! $path || ! Storage::disk('local')->exists($path)) {
            return null;
        }

        return Storage::disk('local')->download($path, basename($path));
    }

    public function confirmImport(): void
    {
        $state = $this->form->getState();
        $relativePath = is_array($state['csv_file'] ?? null)
            ? reset($state['csv_file'])
            : ($state['csv_file'] ?? null);
        $filePath = $this->resolveUploadedFilePath($relativePath);

        if (! $filePath || ! is_file($filePath)) {
            Notification::make()
                ->title('Uploaded CSV file could not be found.')
                ->danger()
                ->send();

            return;
        }

        $batch = ImportBatch::query()->create([
            'source_id' => (int) $state['source_id'],
            'type_code' => (string) $state['type_code'],
            'file_name' => basename((string) $relativePath),
            'status' => 'queued',
            'created_by' => auth()->id(),
        ]);

        ProcessHardwareImportJob::dispatch($batch->id, $filePath, dryRun: false);

        $this->dryRunResult = null;

        Notification::make()
            ->title("Import batch #{$batch->id} queued.")
            ->success()
            ->send();
    }

    public function table(Table $table): Table
    {
        return $table
            ->query(ImportBatch::query()->with('source')->latest())
            ->columns([
                TextColumn::make('id')
                    ->label('#')
                    ->sortable(),
                TextColumn::make('type_code')
                    ->label('Type')
                    ->badge()
                    ->formatStateUsing(fn (string $state): string => strtoupper($state)),
                TextColumn::make('source.name')
                    ->label('Source'),
                TextColumn::make('file_name')
                    ->label('File')
                    ->limit(30),
                TextColumn::make('status')
                    ->badge()
                    ->color(fn (string $state): string => match ($state) {
                        'completed' => 'success',
                        'importing', 'queued' => 'warning',
                        'failed' => 'danger',
                        default => 'gray',
                    }),
                TextColumn::make('total_rows')
                    ->label('Total')
                    ->numeric(),
                TextColumn::make('inserted')
                    ->numeric(),
                TextColumn::make('updated')
                    ->numeric(),
                TextColumn::make('skipped')
                    ->numeric(),
                TextColumn::make('failed')
                    ->numeric(),
                TextColumn::make('created_at')
                    ->dateTime()
                    ->sortable(),
            ])
            ->recordActions([
                Action::make('download_errors')
                    ->label('Error CSV')
                    ->icon(Heroicon::OutlinedArrowDownTray)
                    ->visible(fn (ImportBatch $record): bool => filled($record->error_report_path) && Storage::disk('local')->exists($record->error_report_path))
                    ->action(fn (ImportBatch $record): StreamedResponse => Storage::disk('local')->download($record->error_report_path, basename($record->error_report_path))),
            ]);
    }

    private function resolveUploadedFilePath(mixed $uploaded): ?string
    {
        $relative = is_array($uploaded) ? reset($uploaded) : $uploaded;
        if (! is_string($relative) || $relative === '') {
            return null;
        }

        return Storage::disk('local')->path($relative);
    }
}

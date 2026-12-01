<?php

namespace App\Filament\Pages;

use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\Scoring\Models\ComponentScore;
use App\Modules\Scoring\Services\ComponentScoringService;
use BackedEnum;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use UnitEnum;

class ScoringCalibration extends Page
{
    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedAdjustmentsHorizontal;

    protected static string|UnitEnum|null $navigationGroup = 'Hardware Catalog';

    protected static ?int $navigationSort = 45;

    protected static ?string $title = 'Scoring Calibration';

    protected string $view = 'filament.pages.scoring-calibration';

    /**
     * @var array<string, mixed>|null
     */
    public ?array $data = [];

    /**
     * @var array<int, array<string, mixed>>
     */
    public array $previewRows = [];

    /**
     * @var array{processed: int, scores_written: int, scoring_version: int}|null
     */
    public ?array $lastRecalculation = null;

    public function mount(): void
    {
        $this->form->fill([
            'scoring_version' => (int) config('hkb.scoring_version', 1),
            'type_code' => 'all',
            'sample_limit' => 10,
        ]);
    }

    public function form(Schema $schema): Schema
    {
        return $schema
            ->components([
                Section::make('Calibration & Recalculation')
                    ->columns(3)
                    ->schema([
                        TextInput::make('scoring_version')
                            ->label('Scoring Version')
                            ->numeric()
                            ->minValue(1)
                            ->default((int) config('hkb.scoring_version', 1))
                            ->required(),
                        Select::make('type_code')
                            ->label('Component Type')
                            ->options([
                                'all' => 'All Scored Types (CPU, GPU, RAM, Storage)',
                                'cpu' => 'CPU',
                                'gpu' => 'GPU',
                                'ram' => 'RAM',
                                'storage' => 'Storage',
                            ])
                            ->default('all')
                            ->required(),
                        TextInput::make('sample_limit')
                            ->label('Sample Components')
                            ->numeric()
                            ->minValue(1)
                            ->maxValue(50)
                            ->default(10)
                            ->required(),
                    ]),
            ])
            ->statePath('data');
    }

    public function previewShifts(ComponentScoringService $scoringService): void
    {
        $state = $this->form->getState();
        $version = max(1, (int) ($state['scoring_version'] ?? config('hkb.scoring_version', 1)));
        $typeCode = ($state['type_code'] ?? 'all') === 'all' ? null : (string) $state['type_code'];
        $limit = max(1, min(50, (int) ($state['sample_limit'] ?? 10)));

        $targetTypes = $typeCode !== null ? [$typeCode] : ComponentScoringService::SCORED_TYPES;
        $typeIds = ComponentType::query()->whereIn('code', $targetTypes)->pluck('id')->all();

        $components = HardwareComponent::query()
            ->whereIn('type_id', $typeIds)
            ->with(['type', 'cpuSpec', 'gpuSpec', 'ramSpec', 'storageSpec'])
            ->orderBy('id')
            ->limit($limit)
            ->get();

        $existingByComponent = ComponentScore::query()
            ->whereIn('component_id', $components->pluck('id'))
            ->where('scoring_version', $version)
            ->get()
            ->groupBy('component_id');

        $rows = [];
        foreach ($components as $component) {
            $preview = $scoringService->previewComponent($component);
            $existing = ($existingByComponent->get($component->id) ?? collect())->keyBy('metric_key');

            foreach ($preview['metrics'] as $metricKey => $metricData) {
                $current = $existing->get($metricKey);
                $currentScore = $current ? (float) $current->normalized_score : null;
                $projectedScore = (float) $metricData['normalized_score'];
                $isMeasured = $current !== null && $current->confidence === 'measured';

                $rows[] = [
                    'component' => $component->display_name,
                    'type' => strtoupper((string) $preview['type_code']),
                    'metric_key' => $metricKey,
                    'current_score' => $currentScore,
                    'projected_score' => $isMeasured ? $currentScore : $projectedScore,
                    'delta' => ($currentScore !== null && ! $isMeasured) ? round($projectedScore - $currentScore, 2) : null,
                    'confidence' => $isMeasured ? 'measured (preserved)' : $metricData['confidence'],
                ];
            }
        }

        $this->previewRows = $rows;

        Notification::make()
            ->title('Score shift preview ready')
            ->body(sprintf('Previewed %d metric rows across %d sample components (v%d).', count($rows), $components->count(), $version))
            ->info()
            ->send();
    }

    public function runRecalculation(ComponentScoringService $scoringService): void
    {
        $state = $this->form->getState();
        $version = max(1, (int) ($state['scoring_version'] ?? config('hkb.scoring_version', 1)));
        $typeCode = ($state['type_code'] ?? 'all') === 'all' ? null : (string) $state['type_code'];

        $this->lastRecalculation = $scoringService->recalculateAll($version, $typeCode);

        $this->previewShifts($scoringService);

        Notification::make()
            ->title('Hardware scores recalculated')
            ->body(sprintf(
                'Processed %d components and wrote %d scores for scoring_version %d.',
                $this->lastRecalculation['processed'],
                $this->lastRecalculation['scores_written'],
                $this->lastRecalculation['scoring_version']
            ))
            ->success()
            ->send();
    }
}

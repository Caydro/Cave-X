<?php

namespace App\Modules\HardwareCatalog\Import;

use App\Modules\HardwareCatalog\Models\ComponentAlias;
use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\ImportBatch;
use App\Modules\HardwareCatalog\Models\Manufacturer;
use App\Modules\HardwareCatalog\Models\TypedSpecModel;
use App\Modules\HardwareCatalog\Services\ListSummaryBuilder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use InvalidArgumentException;
use RuntimeException;

class HardwareCsvImporter
{
    private const BASE_COLUMNS = [
        'family',
        'model',
        'display_name',
        'codename',
        'architecture',
        'segment',
        'release_date',
        'release_year',
        'msrp_usd_cents',
        'data_status',
    ];

    public function __construct(
        private readonly HardwareRowValidator $validator,
        private readonly ListSummaryBuilder $listSummaryBuilder,
    ) {}

    public function import(
        string $filePath,
        string $typeCode,
        int $sourceId,
        bool $dryRun = false,
        ?ImportBatch $batch = null,
        int $chunkSize = 500,
    ): ImportResult {
        if (! in_array($typeCode, CsvTemplateService::T1_TYPES, true)) {
            throw new InvalidArgumentException("Unsupported T1 component type [{$typeCode}].");
        }

        if (! is_file($filePath) || ! is_readable($filePath)) {
            throw new RuntimeException("Import CSV file is not readable: {$filePath}");
        }

        $componentType = ComponentType::query()->where('code', $typeCode)->first();
        if (! $componentType) {
            throw new RuntimeException("ComponentType [{$typeCode}] does not exist in database.");
        }

        $manufacturers = $this->loadManufacturerMap();
        $specClass = HardwareComponent::TYPE_SPEC_CLASSES[$typeCode] ?? null;
        if (! $specClass || ! is_subclass_of($specClass, TypedSpecModel::class)) {
            throw new RuntimeException("No TypedSpecModel registered for [{$typeCode}].");
        }

        $handle = fopen($filePath, 'rb');
        if ($handle === false) {
            throw new RuntimeException("Failed to open CSV file: {$filePath}");
        }

        $totalRows = 0;
        $inserted = 0;
        $updated = 0;
        $skipped = 0;
        $failed = 0;
        $errors = [];
        $headers = [];

        try {
            $rawHeaders = fgetcsv($handle);
            if ($rawHeaders === false) {
                throw new RuntimeException("CSV file is empty: {$filePath}");
            }

            $headers = $this->normalizeHeaders($rawHeaders);
            $chunk = [];
            $rowNumber = 1; // 1-based header; data starts at row 2

            while (($rawValues = fgetcsv($handle)) !== false) {
                $rowNumber++;

                if ($this->isEmptyCsvRow($rawValues)) {
                    continue;
                }

                $totalRows++;
                $assocRow = $this->combineRow($headers, $rawValues);
                $chunk[] = ['rowNumber' => $rowNumber, 'raw' => $assocRow];

                if (count($chunk) >= $chunkSize) {
                    $this->processChunk(
                        $chunk,
                        $typeCode,
                        $componentType->id,
                        $sourceId,
                        $specClass,
                        $manufacturers,
                        $dryRun,
                        $inserted,
                        $updated,
                        $skipped,
                        $failed,
                        $errors
                    );
                    $chunk = [];
                }
            }

            if ($chunk !== []) {
                $this->processChunk(
                    $chunk,
                    $typeCode,
                    $componentType->id,
                    $sourceId,
                    $specClass,
                    $manufacturers,
                    $dryRun,
                    $inserted,
                    $updated,
                    $skipped,
                    $failed,
                    $errors
                );
            }
        } finally {
            fclose($handle);
        }

        $errorReportPath = null;
        if ($failed > 0) {
            $errorReportPath = $this->writeErrorCsv($typeCode, $headers, $errors);
        }

        $status = 'completed';

        if (! $dryRun && $batch !== null) {
            $batch->update([
                'total_rows' => $totalRows,
                'inserted' => $inserted,
                'updated' => $updated,
                'skipped' => $skipped,
                'failed' => $failed,
                'status' => $status,
                'error_report_path' => $errorReportPath,
            ]);
        }

        return new ImportResult(
            totalRows: $totalRows,
            inserted: $inserted,
            updated: $updated,
            skipped: $skipped,
            failed: $failed,
            status: $status,
            errorReportPath: $errorReportPath,
            errors: $errors,
        );
    }

    /**
     * @param  array<int, array{rowNumber: int, raw: array<string, mixed>}>  $chunk
     * @param  class-string<TypedSpecModel>  $specClass
     * @param  array<string, Manufacturer>  $manufacturers
     * @param  array<int, array{row: int, errors: string[], raw: array<string, mixed>}>  $errors
     */
    private function processChunk(
        array $chunk,
        string $typeCode,
        int $typeId,
        int $sourceId,
        string $specClass,
        array $manufacturers,
        bool $dryRun,
        int &$inserted,
        int &$updated,
        int &$skipped,
        int &$failed,
        array &$errors,
    ): void {
        $processor = function () use (
            $chunk,
            $typeCode,
            $typeId,
            $sourceId,
            $specClass,
            $manufacturers,
            $dryRun,
            &$inserted,
            &$updated,
            &$skipped,
            &$failed,
            &$errors
        ): void {
            foreach ($chunk as $entry) {
                $rowNumber = $entry['rowNumber'];
                $rawRow = $entry['raw'];

                $validation = $this->validator->validate($typeCode, $rawRow);
                if (! $validation['valid']) {
                    $failed++;
                    $errors[] = [
                        'row' => $rowNumber,
                        'errors' => $validation['errors'],
                        'raw' => $rawRow,
                    ];

                    continue;
                }

                $data = $validation['data'];
                $manufacturerKey = strtolower(trim((string) $data['manufacturer']));
                $manufacturer = $manufacturers[$manufacturerKey] ?? null;

                if (! $manufacturer) {
                    $failed++;
                    $errors[] = [
                        'row' => $rowNumber,
                        'errors' => ["Unknown manufacturer [{$data['manufacturer']}]."],
                        'raw' => $rawRow,
                    ];

                    continue;
                }

                $model = (string) $data['model'];
                $displayName = isset($data['display_name']) && $data['display_name'] !== null
                    ? (string) $data['display_name']
                    : trim($manufacturer->name.' '.$model);

                $existing = $this->findExistingComponent($typeId, $manufacturer, $model, $displayName);

                $baseAttributes = $this->extractBaseAttributes($data, $typeId, $manufacturer->id, $displayName, $sourceId);
                $specAttributes = $this->extractSpecAttributes($data, $specClass);
                $aliases = $this->parseAliases($data['aliases'] ?? null);

                if ($existing === null) {
                    if ($dryRun) {
                        $inserted++;

                        continue;
                    }

                    $baseAttributes['slug'] = $this->generateUniqueSlug($manufacturer->name, $model);

                    $component = new HardwareComponent($baseAttributes);
                    $component->save();

                    /** @var TypedSpecModel $spec */
                    $spec = new $specClass(array_merge($specAttributes, [
                        'component_id' => $component->id,
                        'manufacturer_id' => $component->manufacturer_id,
                        'release_year' => $component->release_year,
                    ]));
                    $spec->save();

                    $this->syncAliases($component->id, $aliases);
                    $this->refreshComponentSummary($component, $spec);

                    $inserted++;

                    continue;
                }

                $componentChanged = $this->hasComponentChanges($existing, $baseAttributes);
                /** @var TypedSpecModel|null $existingSpec */
                $existingSpec = $specClass::query()->where('component_id', $existing->id)->first();
                $specChanged = $this->hasSpecChanges($existingSpec, $specAttributes, $manufacturer->id, $baseAttributes['release_year']);
                $aliasesChanged = $this->hasAliasChanges($existing->id, $aliases);

                if (! $componentChanged && ! $specChanged && ! $aliasesChanged) {
                    $skipped++;

                    continue;
                }

                if ($dryRun) {
                    $updated++;

                    continue;
                }

                if ($componentChanged) {
                    $existing->fill($baseAttributes);
                    $existing->save();
                }

                if ($existingSpec === null) {
                    /** @var TypedSpecModel $spec */
                    $spec = new $specClass(array_merge($specAttributes, [
                        'component_id' => $existing->id,
                        'manufacturer_id' => $existing->manufacturer_id,
                        'release_year' => $existing->release_year,
                    ]));
                    $spec->save();
                } elseif ($specChanged) {
                    $existingSpec->fill(array_merge($specAttributes, [
                        'manufacturer_id' => $existing->manufacturer_id,
                        'release_year' => $existing->release_year,
                    ]));
                    $existingSpec->save();
                    $spec = $existingSpec;
                } else {
                    $spec = $existingSpec;
                }

                if ($aliasesChanged) {
                    $this->syncAliases($existing->id, $aliases);
                }

                $this->refreshComponentSummary($existing, $spec);
                $updated++;
            }
        };

        if ($dryRun) {
            $processor();

            return;
        }

        DB::transaction($processor);
    }

    private function findExistingComponent(
        int $typeId,
        Manufacturer $manufacturer,
        string $model,
        string $displayName,
    ): ?HardwareComponent {
        $direct = HardwareComponent::query()
            ->where('type_id', $typeId)
            ->where('manufacturer_id', $manufacturer->id)
            ->where('model', $model)
            ->first();

        if ($direct !== null) {
            return $direct;
        }

        $aliasCandidates = array_values(array_unique(array_filter([
            $model,
            $displayName,
            trim($manufacturer->name.' '.$model),
        ])));

        if ($aliasCandidates === []) {
            return null;
        }

        $aliasMatch = ComponentAlias::query()
            ->whereIn('alias', $aliasCandidates)
            ->whereHas('component', static fn ($q) => $q->where('type_id', $typeId))
            ->with('component')
            ->first();

        return $aliasMatch?->component;
    }

    /**
     * @param  array<string, mixed>  $data
     * @return array<string, mixed>
     */
    private function extractBaseAttributes(
        array $data,
        int $typeId,
        int $manufacturerId,
        string $displayName,
        int $sourceId,
    ): array {
        $releaseYear = $data['release_year'] ?? null;
        if ($releaseYear === null && ! empty($data['release_date'])) {
            $releaseYear = (int) substr((string) $data['release_date'], 0, 4);
        }

        $attributes = [
            'type_id' => $typeId,
            'manufacturer_id' => $manufacturerId,
            'model' => (string) $data['model'],
            'display_name' => $displayName,
            'source_id' => $sourceId,
            'data_status' => $data['data_status'] ?? 'draft',
            'release_year' => $releaseYear,
        ];

        foreach (self::BASE_COLUMNS as $column) {
            if (in_array($column, ['model', 'display_name', 'data_status', 'release_year'], true)) {
                continue;
            }

            if (array_key_exists($column, $data)) {
                $attributes[$column] = $data[$column];
            }
        }

        return $attributes;
    }

    /**
     * @param  array<string, mixed>  $data
     * @param  class-string<TypedSpecModel>  $specClass
     * @return array<string, mixed>
     */
    private function extractSpecAttributes(array $data, string $specClass): array
    {
        $specInstance = new $specClass;
        $fillable = array_diff($specInstance->getFillable(), ['component_id', 'manufacturer_id', 'release_year']);

        $attributes = [];
        foreach ($fillable as $field) {
            if (array_key_exists($field, $data)) {
                $attributes[$field] = $data[$field];
            }
        }

        return $attributes;
    }

    /**
     * @param  array<string, mixed>  $incoming
     */
    private function hasComponentChanges(HardwareComponent $existing, array $incoming): bool
    {
        foreach ($incoming as $key => $value) {
            if ($key === 'model') {
                // If matched via alias, preserve canonical model unless explicitly different?
                // Updating model on alias match would break canonical identity; keep canonical model if matched by alias.
                continue;
            }

            $current = $existing->getAttribute($key);
            if ($key === 'release_date' && $current !== null) {
                $current = $current->format('Y-m-d');
            }

            if ($this->valuesDiffer($current, $value)) {
                return true;
            }
        }

        return false;
    }

    /**
     * @param  array<string, mixed>  $incoming
     */
    private function hasSpecChanges(
        ?TypedSpecModel $existingSpec,
        array $incoming,
        int $manufacturerId,
        ?int $releaseYear,
    ): bool {
        if ($existingSpec === null) {
            return true;
        }

        if ((int) $existingSpec->manufacturer_id !== $manufacturerId) {
            return true;
        }

        if ($existingSpec->release_year !== $releaseYear) {
            return true;
        }

        foreach ($incoming as $key => $value) {
            if ($this->valuesDiffer($existingSpec->getAttribute($key), $value)) {
                return true;
            }
        }

        return false;
    }

    private function valuesDiffer(mixed $current, mixed $incoming): bool
    {
        if ($current === null && $incoming === null) {
            return false;
        }

        if (is_bool($current) || is_bool($incoming)) {
            return (bool) $current !== (bool) $incoming;
        }

        if (is_numeric($current) && is_numeric($incoming)) {
            return abs((float) $current - (float) $incoming) > 0.0001;
        }

        return (string) $current !== (string) $incoming;
    }

    /**
     * @return string[]
     */
    private function parseAliases(mixed $rawAliases): array
    {
        if (! is_string($rawAliases) || trim($rawAliases) === '') {
            return [];
        }

        return array_values(array_unique(array_filter(array_map(
            static fn (string $item) => trim($item),
            explode('|', $rawAliases)
        ))));
    }

    /**
     * @param  string[]  $aliases
     */
    private function hasAliasChanges(int $componentId, array $aliases): bool
    {
        if ($aliases === []) {
            return false;
        }

        $existingAliases = ComponentAlias::query()
            ->where('component_id', $componentId)
            ->pluck('alias')
            ->all();

        return array_diff($aliases, $existingAliases) !== [];
    }

    /**
     * @param  string[]  $aliases
     */
    private function syncAliases(int $componentId, array $aliases): void
    {
        foreach ($aliases as $alias) {
            ComponentAlias::query()->firstOrCreate([
                'component_id' => $componentId,
                'alias' => $alias,
            ]);
        }
    }

    private function refreshComponentSummary(HardwareComponent $component, TypedSpecModel $spec): void
    {
        $summary = $this->listSummaryBuilder->build($component, $spec);

        $component->forceFill([
            'completeness_score' => $summary['completeness_score'],
            'list_summary_json' => $summary['list_summary_json'],
        ])->saveQuietly();
    }

    private function generateUniqueSlug(string $manufacturerName, string $model): string
    {
        $base = Str::slug($manufacturerName.' '.$model);
        if ($base === '') {
            $base = 'component-'.Str::lower(Str::random(8));
        }

        $slug = $base;
        $counter = 2;

        while (HardwareComponent::withTrashed()->where('slug', $slug)->exists()) {
            $slug = "{$base}-{$counter}";
            $counter++;
        }

        return $slug;
    }

    /**
     * @return array<string, Manufacturer>
     */
    private function loadManufacturerMap(): array
    {
        $map = [];
        foreach (Manufacturer::all() as $manufacturer) {
            $map[strtolower($manufacturer->name)] = $manufacturer;
            $map[strtolower($manufacturer->slug)] = $manufacturer;
        }

        return $map;
    }

    /**
     * @param  array<int, string|null>  $rawHeaders
     * @return string[]
     */
    private function normalizeHeaders(array $rawHeaders): array
    {
        return array_map(static function (?string $header, int $index): string {
            $value = (string) $header;
            if ($index === 0) {
                $value = preg_replace('/^\xEF\xBB\xBF/', '', $value) ?? $value;
            }

            return trim($value);
        }, $rawHeaders, array_keys($rawHeaders));
    }

    /**
     * @param  array<int, string|null>  $row
     */
    private function isEmptyCsvRow(array $row): bool
    {
        foreach ($row as $cell) {
            if ($cell !== null && trim((string) $cell) !== '') {
                return false;
            }
        }

        return true;
    }

    /**
     * @param  string[]  $headers
     * @param  array<int, string|null>  $values
     * @return array<string, mixed>
     */
    private function combineRow(array $headers, array $values): array
    {
        $assoc = [];
        foreach ($headers as $index => $header) {
            if ($header === '') {
                continue;
            }
            $assoc[$header] = $values[$index] ?? null;
        }

        return $assoc;
    }

    /**
     * @param  string[]  $headers
     * @param  array<int, array{row: int, errors: string[], raw: array<string, mixed>}>  $errors
     */
    private function writeErrorCsv(string $typeCode, array $headers, array $errors): string
    {
        $relativePath = sprintf(
            'imports/errors/import_errors_%s_%s_%s.csv',
            $typeCode,
            date('Ymd_His'),
            Str::lower(Str::random(6))
        );

        $handle = fopen('php://temp', 'r+');
        fputcsv($handle, array_merge(['row_number', 'error_reason'], $headers));

        foreach ($errors as $errorEntry) {
            $rowValues = [
                (string) $errorEntry['row'],
                implode('; ', $errorEntry['errors']),
            ];

            foreach ($headers as $header) {
                $rowValues[] = (string) ($errorEntry['raw'][$header] ?? '');
            }

            fputcsv($handle, $rowValues);
        }

        rewind($handle);
        $csvContent = stream_get_contents($handle);
        fclose($handle);

        Storage::disk('local')->put($relativePath, $csvContent === false ? '' : $csvContent);

        return $relativePath;
    }
}

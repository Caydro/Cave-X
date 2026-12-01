<?php

namespace Tests\Feature;

use App\Modules\HardwareCatalog\Import\CsvTemplateService;
use App\Modules\HardwareCatalog\Import\HardwareCsvImporter;
use App\Modules\HardwareCatalog\Import\HardwareRowValidator;
use App\Modules\HardwareCatalog\Import\ProcessHardwareImportJob;
use App\Modules\HardwareCatalog\Import\UnitNormalizer;
use App\Modules\HardwareCatalog\Models\ComponentAlias;
use App\Modules\HardwareCatalog\Models\CpuSpec;
use App\Modules\HardwareCatalog\Models\DataSource;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\ImportBatch;
use App\Modules\HardwareCatalog\Models\StorageSpec;
use Database\Seeders\HardwareBaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use InvalidArgumentException;
use Tests\TestCase;

class HardwareImportPipelineTest extends TestCase
{
    use RefreshDatabase;

    private DataSource $source;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(HardwareBaseSeeder::class);
        $this->source = DataSource::query()->firstOrFail();
    }

    public function test_csv_template_service_generates_templates_for_all_nine_t1_types(): void
    {
        $service = app(CsvTemplateService::class);
        $types = $service->supportedTypes();

        $this->assertCount(9, $types);
        $this->assertSame(['cpu', 'gpu', 'motherboard', 'ram', 'storage', 'psu', 'case', 'cooler', 'monitor'], $types);

        foreach ($types as $type) {
            $csv = $service->generateCsv($type);
            $lines = array_values(array_filter(explode("\n", trim($csv))));
            $this->assertCount(2, $lines, "Template for {$type} must have header + example row.");

            $headers = str_getcsv($lines[0]);
            $row = str_getcsv($lines[1]);
            $this->assertSameSize($headers, $row, "Header/row column count mismatch for {$type}.");
            $this->assertContains('manufacturer', $headers);
            $this->assertContains('model', $headers);

            $response = $service->downloadResponse($type);
            $this->assertSame(200, $response->getStatusCode());
            $this->assertStringContainsString('text/csv', (string) $response->headers->get('Content-Type'));
        }

        $this->expectException(InvalidArgumentException::class);
        $service->generateCsv('laptop');
    }

    public function test_unit_normalizer_and_validator_handle_units_and_reject_invalid_rows(): void
    {
        $normalizer = app(UnitNormalizer::class);
        $validator = app(HardwareRowValidator::class);

        $normalizedCpu = $normalizer->normalize('cpu', [
            'manufacturer' => 'AMD',
            'model' => 'Ryzen 5 7600',
            'base_clock_mhz' => '3.8 GHz',
            'boost_clock_mhz' => '5.1GHz',
            'l3_cache_mb' => '32768 KB',
            'tdp_w' => '65 W',
            'msrp_usd' => '$229.00',
            'has_igpu' => 'yes',
            'memory_types' => 'ddr5',
            'release_date' => '2023-01-10',
        ]);

        $this->assertSame(3800, $normalizedCpu['base_clock_mhz']);
        $this->assertSame(5100, $normalizedCpu['boost_clock_mhz']);
        $this->assertSame(32.0, $normalizedCpu['l3_cache_mb']);
        $this->assertSame(65, $normalizedCpu['tdp_w']);
        $this->assertSame(22900, $normalizedCpu['msrp_usd_cents']);
        $this->assertTrue($normalizedCpu['has_igpu']);
        $this->assertSame('DDR5', $normalizedCpu['memory_types']);
        $this->assertSame(2023, $normalizedCpu['release_year']);

        $normalizedStorage = $normalizer->normalize('storage', [
            'manufacturer' => 'Samsung',
            'model' => '990 PRO 2TB',
            'kind' => 'NVMe',
            'capacity_gb' => '2 TB',
            'seq_read_mbs' => '7.45 GB/s',
        ]);

        $this->assertSame('nvme', $normalizedStorage['kind']);
        $this->assertSame(2000, $normalizedStorage['capacity_gb']);
        $this->assertSame(7450, $normalizedStorage['seq_read_mbs']);

        $badResult = $validator->validate('storage', [
            'manufacturer' => 'Samsung',
            'model' => '',
            'kind' => 'tape_drive',
            'segment' => 'invalid_segment',
        ]);

        $this->assertFalse($badResult['valid']);
        $this->assertNotEmpty($badResult['errors']);
    }

    public function test_dry_run_counts_without_writing_to_database(): void
    {
        $csvPath = $this->createTempCsv([
            ['manufacturer', 'model', 'display_name', 'release_year', 'socket', 'cores', 'threads', 'base_clock_mhz', 'boost_clock_mhz', 'tdp_w'],
            ['AMD', 'Ryzen 7 7800X3D', 'AMD Ryzen 7 7800X3D', '2023', 'AM5', '8', '16', '4.2 GHz', '5.0 GHz', '120 W'],
            ['', 'Missing Manufacturer', 'Bad Row', '2023', 'AM5', '8', '16', '4200', '5000', '120'],
        ]);

        $importer = app(HardwareCsvImporter::class);
        $result = $importer->import($csvPath, 'cpu', $this->source->id, dryRun: true);

        $this->assertSame(2, $result->totalRows);
        $this->assertSame(1, $result->inserted);
        $this->assertSame(0, $result->updated);
        $this->assertSame(0, $result->skipped);
        $this->assertSame(1, $result->failed);

        $this->assertSame(0, HardwareComponent::count());
        $this->assertSame(0, CpuSpec::count());

        @unlink($csvPath);
        if ($result->errorReportPath) {
            Storage::disk('local')->delete($result->errorReportPath);
        }
    }

    public function test_idempotent_upsert_alias_match_unit_normalization_and_list_summary_sync(): void
    {
        $importer = app(HardwareCsvImporter::class);

        // 1. Initial import with unit-suffixed values + aliases
        $csvPath1 = $this->createTempCsv([
            ['manufacturer', 'model', 'display_name', 'family', 'release_date', 'segment', 'aliases', 'socket', 'cores', 'threads', 'base_clock_mhz', 'boost_clock_mhz', 'tdp_w'],
            ['AMD', 'Ryzen 7 7800X3D', 'AMD Ryzen 7 7800X3D', 'Ryzen 7', '2023-04-06', 'enthusiast', '7800X3D|100-100000910WOF', 'AM5', '8', '16', '4.2 GHz', '5.0 GHz', '120 W'],
        ]);

        $first = $importer->import($csvPath1, 'cpu', $this->source->id, dryRun: false);
        $this->assertSame(1, $first->inserted);
        $this->assertSame(0, $first->updated);
        $this->assertSame(0, $first->skipped);
        $this->assertSame(0, $first->failed);

        $component = HardwareComponent::query()->where('model', 'Ryzen 7 7800X3D')->firstOrFail();
        $cpuSpec = CpuSpec::query()->where('component_id', $component->id)->firstOrFail();

        $this->assertSame(2023, $component->release_year);
        $this->assertSame(2023, $cpuSpec->release_year);
        $this->assertSame($component->manufacturer_id, $cpuSpec->manufacturer_id);
        $this->assertSame(4200, $cpuSpec->base_clock_mhz);
        $this->assertSame(5000, $cpuSpec->boost_clock_mhz);
        $this->assertSame(120, $cpuSpec->tdp_w);
        $this->assertGreaterThan(0, $component->completeness_score);
        $this->assertSame('AM5', $component->list_summary_json['specs']['socket'] ?? null);
        $this->assertSame('8C / 16T', $component->list_summary_json['specs']['cores'] ?? null);
        $this->assertSame(5000, $component->list_summary_json['specs']['boost_clock_mhz'] ?? null);
        $this->assertSame(120, $component->list_summary_json['specs']['tdp_w'] ?? null);
        $this->assertSame(2, ComponentAlias::where('component_id', $component->id)->count());

        // 2. Re-import identical CSV -> skipped
        $second = $importer->import($csvPath1, 'cpu', $this->source->id, dryRun: false);
        $this->assertSame(0, $second->inserted);
        $this->assertSame(0, $second->updated);
        $this->assertSame(1, $second->skipped);
        $this->assertSame(1, HardwareComponent::count());

        // 3. Import using alias ("7800X3D") with updated boost clock -> matches existing & updates list_summary_json
        $csvPath2 = $this->createTempCsv([
            ['manufacturer', 'model', 'display_name', 'family', 'release_date', 'segment', 'aliases', 'socket', 'cores', 'threads', 'base_clock_mhz', 'boost_clock_mhz', 'tdp_w'],
            ['AMD', '7800X3D', 'AMD Ryzen 7 7800X3D', 'Ryzen 7', '2023-04-06', 'enthusiast', '7800X3D|100-100000910WOF', 'AM5', '8', '16', '4.2 GHz', '5.05 GHz', '120 W'],
        ]);

        $third = $importer->import($csvPath2, 'cpu', $this->source->id, dryRun: false);
        $this->assertSame(0, $third->inserted);
        $this->assertSame(1, $third->updated);
        $this->assertSame(0, $third->skipped);
        $this->assertSame(1, HardwareComponent::count());

        $component->refresh();
        $cpuSpec->refresh();
        $this->assertSame(5050, $cpuSpec->boost_clock_mhz);
        $this->assertSame(5050, $component->list_summary_json['specs']['boost_clock_mhz'] ?? null);

        @unlink($csvPath1);
        @unlink($csvPath2);
    }

    public function test_bad_rows_export_error_csv_and_update_import_batch_via_job(): void
    {
        $csvPath = $this->createTempCsv([
            ['manufacturer', 'model', 'display_name', 'release_year', 'kind', 'capacity_gb', 'interface'],
            ['Samsung', 'MZ-V9P2T0B/AM', 'Samsung 990 PRO 2TB', '2022', 'nvme', '2 TB', 'PCIe 4.0 x4'],
            ['UnknownBrand', 'X100', 'Unknown X100', '2023', 'nvme', '1 TB', 'PCIe 4.0 x4'],
            ['Samsung', 'BAD-KIND', 'Samsung Bad Kind', '2023', 'floppy', '1 TB', 'SATA'],
        ]);

        $batch = ImportBatch::create([
            'source_id' => $this->source->id,
            'type_code' => 'storage',
            'file_name' => 'storage_import.csv',
            'status' => 'uploaded',
        ]);

        ProcessHardwareImportJob::dispatchSync($batch->id, $csvPath, false, 500);

        $batch->refresh();
        $this->assertSame('completed', $batch->status);
        $this->assertSame(3, $batch->total_rows);
        $this->assertSame(1, $batch->inserted);
        $this->assertSame(0, $batch->updated);
        $this->assertSame(0, $batch->skipped);
        $this->assertSame(2, $batch->failed);
        $this->assertNotNull($batch->error_report_path);
        $this->assertStringStartsWith('imports/errors/', $batch->error_report_path);
        $this->assertTrue(Storage::disk('local')->exists($batch->error_report_path));

        $errorCsv = Storage::disk('local')->get($batch->error_report_path);
        $this->assertStringContainsString('row_number,error_reason', $errorCsv);
        $this->assertStringContainsString('Unknown manufacturer [UnknownBrand]', $errorCsv);
        $this->assertStringContainsString('floppy', $errorCsv);

        $storageSpec = StorageSpec::query()->firstOrFail();
        $this->assertSame(2000, $storageSpec->capacity_gb);

        @unlink($csvPath);
        Storage::disk('local')->delete($batch->error_report_path);
    }

    public function test_importer_streams_more_than_500_rows_in_chunks(): void
    {
        $rows = [
            ['manufacturer', 'model', 'display_name', 'release_year', 'socket', 'cores', 'threads', 'base_clock_mhz', 'boost_clock_mhz', 'tdp_w'],
        ];

        for ($i = 1; $i <= 550; $i++) {
            $rows[] = ['Intel', "Core-i5-Test-{$i}", "Intel Core i5 Test {$i}", '2024', 'LGA1700', '14', '20', '3500', '5300', '125'];
        }

        $csvPath = $this->createTempCsv($rows);
        $importer = app(HardwareCsvImporter::class);

        $result = $importer->import($csvPath, 'cpu', $this->source->id, dryRun: false, chunkSize: 500);

        $this->assertSame(550, $result->totalRows);
        $this->assertSame(550, $result->inserted);
        $this->assertSame(0, $result->failed);
        $this->assertSame(550, HardwareComponent::count());
        $this->assertSame(550, CpuSpec::count());

        @unlink($csvPath);
    }

    /**
     * @param  array<int, array<int, string>>  $rows
     */
    private function createTempCsv(array $rows): string
    {
        $path = tempnam(sys_get_temp_dir(), 'hkb_import_').'.csv';
        $handle = fopen($path, 'wb');
        foreach ($rows as $row) {
            fputcsv($handle, $row);
        }
        fclose($handle);

        return $path;
    }
}

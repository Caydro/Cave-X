<?php

namespace Tests\Feature;

use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\CpuSpec;
use App\Modules\HardwareCatalog\Models\DataSource;
use App\Modules\HardwareCatalog\Models\GpuSpec;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\Manufacturer;
use App\Modules\HardwareCatalog\Models\RamSpec;
use App\Modules\HardwareCatalog\Models\StorageSpec;
use App\Modules\Scoring\Models\ComponentScore;
use App\Modules\Scoring\Services\ComponentScoringService;
use App\Modules\Scoring\Services\ScoreNormalizer;
use Database\Seeders\HardwareBaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class HardwareScoringEngineTest extends TestCase
{
    use RefreshDatabase;

    private ComponentScoringService $scoringService;

    private ScoreNormalizer $normalizer;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(HardwareBaseSeeder::class);
        $this->scoringService = app(ComponentScoringService::class);
        $this->normalizer = app(ScoreNormalizer::class);
    }

    public function test_score_normalizer_is_deterministic_logarithmic_clamped_and_monotonic(): void
    {
        $this->assertSame(0.0, $this->normalizer->normalize(1.0, 2.0, 12.0));
        $this->assertSame(0.0, $this->normalizer->normalize(2.0, 2.0, 12.0));
        $this->assertSame(100.0, $this->normalizer->normalize(12.0, 2.0, 12.0));
        $this->assertSame(100.0, $this->normalizer->normalize(50.0, 2.0, 12.0));

        $low = $this->normalizer->normalize(3.0, 2.0, 12.0);
        $mid = $this->normalizer->normalize(6.0, 2.0, 12.0);
        $high = $this->normalizer->normalize(10.0, 2.0, 12.0);

        $this->assertGreaterThan($low, $mid);
        $this->assertGreaterThan($mid, $high);
        $this->assertSame($mid, $this->normalizer->normalize(6.0, 2.0, 12.0));
    }

    public function test_cpu_gpu_ram_storage_golden_monotonicity_and_realistic_ordering(): void
    {
        $sourceId = DataSource::query()->value('id');
        $amdId = Manufacturer::where('slug', 'amd')->value('id');
        $intelId = Manufacturer::where('slug', 'intel')->value('id');
        $nvidiaId = Manufacturer::where('slug', 'nvidia')->value('id');
        $corsairId = Manufacturer::where('slug', 'corsair')->value('id');
        $samsungId = Manufacturer::where('slug', 'samsung')->value('id');

        // --- CPU Tiers ---
        $cpuTypeId = ComponentType::where('code', 'cpu')->value('id');

        $cpuFlagship = $this->createComponent($cpuTypeId, $amdId, $sourceId, 'Ryzen 9 9950X', 'Zen 5', 2024);
        CpuSpec::create([
            'component_id' => $cpuFlagship->id,
            'manufacturer_id' => $amdId,
            'release_year' => 2024,
            'cores' => 16,
            'threads' => 32,
            'base_clock_mhz' => 4300,
            'boost_clock_mhz' => 5700,
            'tdp_w' => 170,
        ]);

        $cpuMid = $this->createComponent($cpuTypeId, $amdId, $sourceId, 'Ryzen 5 7600X', 'Zen 4', 2022);
        CpuSpec::create([
            'component_id' => $cpuMid->id,
            'manufacturer_id' => $amdId,
            'release_year' => 2022,
            'cores' => 6,
            'threads' => 12,
            'base_clock_mhz' => 4700,
            'boost_clock_mhz' => 5300,
            'tdp_w' => 105,
        ]);

        $cpuEntry = $this->createComponent($cpuTypeId, $intelId, $sourceId, 'Core i3-6100', 'Skylake', 2015);
        CpuSpec::create([
            'component_id' => $cpuEntry->id,
            'manufacturer_id' => $intelId,
            'release_year' => 2015,
            'cores' => 2,
            'threads' => 4,
            'base_clock_mhz' => 3700,
            'boost_clock_mhz' => 3700,
            'tdp_w' => 51,
        ]);

        $fCpu = $this->scoringService->scoreComponent($cpuFlagship);
        $mCpu = $this->scoringService->scoreComponent($cpuMid);
        $eCpu = $this->scoringService->scoreComponent($cpuEntry);

        $this->assertArrayHasKey('cpu_single', $fCpu);
        $this->assertArrayHasKey('cpu_multi', $fCpu);
        $this->assertArrayHasKey('cpu_efficiency', $fCpu);
        $this->assertGreaterThan($mCpu['cpu_single']['normalized_score'], $fCpu['cpu_single']['normalized_score']);
        $this->assertGreaterThan($eCpu['cpu_single']['normalized_score'], $mCpu['cpu_single']['normalized_score']);
        $this->assertGreaterThan($mCpu['cpu_multi']['normalized_score'], $fCpu['cpu_multi']['normalized_score']);
        $this->assertGreaterThan($eCpu['cpu_multi']['normalized_score'], $mCpu['cpu_multi']['normalized_score']);

        // --- GPU Tiers ---
        $gpuTypeId = ComponentType::where('code', 'gpu')->value('id');

        $gpuFlagship = $this->createComponent($gpuTypeId, $nvidiaId, $sourceId, 'GeForce RTX 4090', 'Ada Lovelace', 2022);
        GpuSpec::create([
            'component_id' => $gpuFlagship->id,
            'manufacturer_id' => $nvidiaId,
            'release_year' => 2022,
            'vram_gb' => 24.0,
            'memory_bandwidth_gbs' => 1008.0,
            'shader_units' => 16384,
            'rt_cores' => 128,
            'boost_clock_mhz' => 2520,
            'video_encoders' => '2x NVENC AV1',
        ]);

        $gpuMid = $this->createComponent($gpuTypeId, $nvidiaId, $sourceId, 'GeForce RTX 3060', 'Ampere', 2021);
        GpuSpec::create([
            'component_id' => $gpuMid->id,
            'manufacturer_id' => $nvidiaId,
            'release_year' => 2021,
            'vram_gb' => 12.0,
            'memory_bandwidth_gbs' => 360.0,
            'shader_units' => 3584,
            'rt_cores' => 28,
            'boost_clock_mhz' => 1777,
            'video_encoders' => '1x NVENC HEVC',
        ]);

        $gpuEntry = $this->createComponent($gpuTypeId, $nvidiaId, $sourceId, 'GeForce GTX 1050 Ti', 'Pascal', 2016);
        GpuSpec::create([
            'component_id' => $gpuEntry->id,
            'manufacturer_id' => $nvidiaId,
            'release_year' => 2016,
            'vram_gb' => 4.0,
            'memory_bandwidth_gbs' => 112.0,
            'shader_units' => 768,
            'rt_cores' => null,
            'boost_clock_mhz' => 1392,
            'video_encoders' => '1x NVENC',
        ]);

        $fGpu = $this->scoringService->scoreComponent($gpuFlagship);
        $mGpu = $this->scoringService->scoreComponent($gpuMid);
        $eGpu = $this->scoringService->scoreComponent($gpuEntry);

        foreach (['gpu_raster_1080', 'gpu_raster_1440', 'gpu_raster_4k', 'gpu_compute', 'gpu_encode', 'vram_capacity'] as $metric) {
            $this->assertGreaterThan($mGpu[$metric]['normalized_score'], $fGpu[$metric]['normalized_score'], "Failed flagship > mid for {$metric}");
            $this->assertGreaterThan($eGpu[$metric]['normalized_score'], $mGpu[$metric]['normalized_score'], "Failed mid > entry for {$metric}");
        }
        $this->assertGreaterThan($mGpu['gpu_raytracing']['normalized_score'], $fGpu['gpu_raytracing']['normalized_score']);
        $this->assertArrayNotHasKey('gpu_raytracing', $eGpu);

        // --- RAM Tiers ---
        $ramTypeId = ComponentType::where('code', 'ram')->value('id');

        $ramFlagship = $this->createComponent($ramTypeId, $corsairId, $sourceId, 'Dominator DDR5-6000 32GB', null, 2023);
        RamSpec::create([
            'component_id' => $ramFlagship->id,
            'manufacturer_id' => $corsairId,
            'release_year' => 2023,
            'type' => 'DDR5',
            'capacity_gb' => 32,
            'modules' => 2,
            'speed_mts' => 6000,
        ]);

        $ramMid = $this->createComponent($ramTypeId, $corsairId, $sourceId, 'Vengeance DDR4-3200 16GB', null, 2020);
        RamSpec::create([
            'component_id' => $ramMid->id,
            'manufacturer_id' => $corsairId,
            'release_year' => 2020,
            'type' => 'DDR4',
            'capacity_gb' => 16,
            'modules' => 2,
            'speed_mts' => 3200,
        ]);

        $ramEntry = $this->createComponent($ramTypeId, $corsairId, $sourceId, 'Value DDR4-2400 8GB', null, 2016);
        RamSpec::create([
            'component_id' => $ramEntry->id,
            'manufacturer_id' => $corsairId,
            'release_year' => 2016,
            'type' => 'DDR4',
            'capacity_gb' => 8,
            'modules' => 1,
            'speed_mts' => 2400,
        ]);

        $fRam = $this->scoringService->scoreComponent($ramFlagship);
        $mRam = $this->scoringService->scoreComponent($ramMid);
        $eRam = $this->scoringService->scoreComponent($ramEntry);

        foreach (['ram_capacity', 'ram_bandwidth'] as $metric) {
            $this->assertGreaterThan($mRam[$metric]['normalized_score'], $fRam[$metric]['normalized_score']);
            $this->assertGreaterThan($eRam[$metric]['normalized_score'], $mRam[$metric]['normalized_score']);
        }

        // --- Storage Tiers ---
        $storageTypeId = ComponentType::where('code', 'storage')->value('id');

        $ssdFlagship = $this->createComponent($storageTypeId, $samsungId, $sourceId, '990 PRO 2TB NVMe', null, 2022);
        StorageSpec::create([
            'component_id' => $ssdFlagship->id,
            'manufacturer_id' => $samsungId,
            'release_year' => 2022,
            'kind' => 'nvme',
            'capacity_gb' => 2000,
            'seq_read_mbs' => 7450,
            'seq_write_mbs' => 6900,
            'rand_read_iops' => 1200000,
            'rand_write_iops' => 1550000,
            'endurance_tbw' => 1200,
        ]);

        $ssdMid = $this->createComponent($storageTypeId, $samsungId, $sourceId, '870 EVO 1TB SATA', null, 2021);
        StorageSpec::create([
            'component_id' => $ssdMid->id,
            'manufacturer_id' => $samsungId,
            'release_year' => 2021,
            'kind' => 'sata_ssd',
            'capacity_gb' => 1000,
            'seq_read_mbs' => 560,
            'seq_write_mbs' => 530,
            'rand_read_iops' => 98000,
            'rand_write_iops' => 88000,
            'endurance_tbw' => 600,
        ]);

        $hddEntry = $this->createComponent($storageTypeId, $samsungId, $sourceId, 'Desktop 1TB HDD', null, 2016);
        StorageSpec::create([
            'component_id' => $hddEntry->id,
            'manufacturer_id' => $samsungId,
            'release_year' => 2016,
            'kind' => 'hdd',
            'capacity_gb' => 1000,
            'seq_read_mbs' => 180,
            'seq_write_mbs' => 170,
            'rand_read_iops' => 180,
            'rand_write_iops' => 160,
            'endurance_tbw' => null,
        ]);

        $fStorage = $this->scoringService->scoreComponent($ssdFlagship);
        $mStorage = $this->scoringService->scoreComponent($ssdMid);
        $eStorage = $this->scoringService->scoreComponent($hddEntry);

        foreach (['storage_seq', 'storage_random'] as $metric) {
            $this->assertGreaterThan($mStorage[$metric]['normalized_score'], $fStorage[$metric]['normalized_score']);
            $this->assertGreaterThan($eStorage[$metric]['normalized_score'], $mStorage[$metric]['normalized_score']);
        }
        $this->assertGreaterThan($mStorage['storage_endurance']['normalized_score'], $fStorage['storage_endurance']['normalized_score']);
        $this->assertArrayNotHasKey('storage_endurance', $eStorage);
    }

    public function test_missing_specs_stay_unknown_and_are_never_guessed(): void
    {
        $sourceId = DataSource::query()->value('id');
        $intelId = Manufacturer::where('slug', 'intel')->value('id');
        $cpuTypeId = ComponentType::where('code', 'cpu')->value('id');

        $partialCpu = $this->createComponent($cpuTypeId, $intelId, $sourceId, 'Partial CPU No Cores', 'Alder Lake', 2022);
        CpuSpec::create([
            'component_id' => $partialCpu->id,
            'manufacturer_id' => $intelId,
            'release_year' => 2022,
            'cores' => null,
            'boost_clock_mhz' => 4200,
            'tdp_w' => null,
        ]);

        $partialResult = $this->scoringService->scoreComponent($partialCpu);
        $this->assertArrayHasKey('cpu_single', $partialResult);
        $this->assertArrayNotHasKey('cpu_multi', $partialResult);
        $this->assertArrayNotHasKey('cpu_efficiency', $partialResult);
        $this->assertSame(1, ComponentScore::where('component_id', $partialCpu->id)->count());

        $emptyCpu = $this->createComponent($cpuTypeId, $intelId, $sourceId, 'Empty CPU No Clocks', 'Alder Lake', 2022);
        CpuSpec::create([
            'component_id' => $emptyCpu->id,
            'manufacturer_id' => $intelId,
            'release_year' => 2022,
            'cores' => 8,
            'base_clock_mhz' => null,
            'boost_clock_mhz' => null,
        ]);

        $emptyResult = $this->scoringService->scoreComponent($emptyCpu);
        $this->assertSame([], $emptyResult);
        $this->assertSame(0, ComponentScore::where('component_id', $emptyCpu->id)->count());
    }

    public function test_measured_scores_are_preserved_and_scoring_version_is_isolated(): void
    {
        $sourceId = DataSource::query()->value('id');
        $amdId = Manufacturer::where('slug', 'amd')->value('id');
        $cpuTypeId = ComponentType::where('code', 'cpu')->value('id');

        $cpu = $this->createComponent($cpuTypeId, $amdId, $sourceId, 'Ryzen 7 7800X3D', 'Zen 4', 2023);
        CpuSpec::create([
            'component_id' => $cpu->id,
            'manufacturer_id' => $amdId,
            'release_year' => 2023,
            'cores' => 8,
            'threads' => 16,
            'base_clock_mhz' => 4200,
            'boost_clock_mhz' => 5000,
            'tdp_w' => 120,
        ]);

        ComponentScore::create([
            'component_id' => $cpu->id,
            'metric_key' => 'cpu_single',
            'raw_value' => 2100.0,
            'normalized_score' => 94.50,
            'confidence' => 'measured',
            'scoring_version' => 1,
            'source_id' => $sourceId,
        ]);

        $v1 = $this->scoringService->scoreComponent($cpu, 1);
        $this->assertTrue($v1['cpu_single']['preserved_measured']);
        $this->assertSame(94.50, $v1['cpu_single']['normalized_score']);
        $this->assertSame('measured', $v1['cpu_single']['confidence']);
        $this->assertFalse($v1['cpu_multi']['preserved_measured']);
        $this->assertSame('derived', $v1['cpu_multi']['confidence']);

        // Scoring version 2 should be isolated from version 1
        $v2 = $this->scoringService->scoreComponent($cpu, 2);
        $this->assertFalse($v2['cpu_single']['preserved_measured']);
        $this->assertSame('derived', $v2['cpu_single']['confidence']);

        $v1Row = ComponentScore::where('component_id', $cpu->id)
            ->where('metric_key', 'cpu_single')
            ->where('scoring_version', 1)
            ->first();
        $v2Row = ComponentScore::where('component_id', $cpu->id)
            ->where('metric_key', 'cpu_single')
            ->where('scoring_version', 2)
            ->first();

        $this->assertNotNull($v1Row);
        $this->assertNotNull($v2Row);
        $this->assertSame(94.50, (float) $v1Row->normalized_score);
        $this->assertSame('measured', $v1Row->confidence);
        $this->assertSame('derived', $v2Row->confidence);
    }

    public function test_headline_score_synced_to_list_summary_json_and_recalculate_command(): void
    {
        $sourceId = DataSource::query()->value('id');
        $amdId = Manufacturer::where('slug', 'amd')->value('id');
        $nvidiaId = Manufacturer::where('slug', 'nvidia')->value('id');
        $cpuTypeId = ComponentType::where('code', 'cpu')->value('id');
        $gpuTypeId = ComponentType::where('code', 'gpu')->value('id');

        $cpu = $this->createComponent($cpuTypeId, $amdId, $sourceId, 'Ryzen 5 7600', 'Zen 4', 2023);
        CpuSpec::create([
            'component_id' => $cpu->id,
            'manufacturer_id' => $amdId,
            'release_year' => 2023,
            'cores' => 6,
            'threads' => 12,
            'base_clock_mhz' => 3800,
            'boost_clock_mhz' => 5100,
            'tdp_w' => 65,
        ]);

        $gpu = $this->createComponent($gpuTypeId, $nvidiaId, $sourceId, 'GeForce RTX 4070', 'Ada Lovelace', 2023);
        GpuSpec::create([
            'component_id' => $gpu->id,
            'manufacturer_id' => $nvidiaId,
            'release_year' => 2023,
            'vram_gb' => 12.0,
            'memory_bandwidth_gbs' => 504.2,
            'shader_units' => 5888,
            'rt_cores' => 46,
            'boost_clock_mhz' => 2475,
            'video_encoders' => '1x NVENC AV1',
        ]);

        $this->artisan('hkb:recalculate-scores', [
            '--scoring-version' => 1,
            '--type' => 'cpu',
        ])->assertSuccessful();

        $cpu->refresh();
        $gpu->refresh();

        $this->assertIsArray($cpu->list_summary_json['headline_score']);
        $this->assertSame('cpu_multi', $cpu->list_summary_json['headline_score']['metric_key']);
        $this->assertGreaterThan(0, $cpu->list_summary_json['headline_score']['score']);
        $this->assertNull($gpu->list_summary_json['headline_score']);

        $this->artisan('hkb:recalculate-scores', [
            '--scoring-version' => 1,
        ])->assertSuccessful();

        $gpu->refresh();
        $this->assertIsArray($gpu->list_summary_json['headline_score']);
        $this->assertSame('gpu_raster_1440', $gpu->list_summary_json['headline_score']['metric_key']);
        $this->assertGreaterThan(0, $gpu->list_summary_json['headline_score']['score']);
    }

    private function createComponent(
        int $typeId,
        int $manufacturerId,
        ?int $sourceId,
        string $model,
        ?string $architecture,
        int $releaseYear,
    ): HardwareComponent {
        return HardwareComponent::create([
            'type_id' => $typeId,
            'manufacturer_id' => $manufacturerId,
            'model' => $model,
            'display_name' => $model,
            'slug' => str($model)->slug()->toString().'-'.uniqid(),
            'architecture' => $architecture,
            'release_year' => $releaseYear,
            'source_id' => $sourceId,
            'data_status' => 'verified',
        ]);
    }
}

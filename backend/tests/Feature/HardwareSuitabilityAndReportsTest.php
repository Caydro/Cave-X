<?php

namespace Tests\Feature;

use App\Models\Brand;
use App\Models\Category;
use App\Models\Product;
use App\Models\User;
use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\CoolerSpec;
use App\Modules\HardwareCatalog\Models\CpuSpec;
use App\Modules\HardwareCatalog\Models\DataSource;
use App\Modules\HardwareCatalog\Models\GpuSpec;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\Manufacturer;
use App\Modules\HardwareCatalog\Models\MotherboardSpec;
use App\Modules\HardwareCatalog\Models\PsuSpec;
use App\Modules\HardwareCatalog\Models\RamSpec;
use App\Modules\HardwareCatalog\Models\StorageSpec;
use App\Modules\HardwareCatalog\Models\StoreProductHardwareLink;
use App\Modules\Reports\Models\BuildReport;
use App\Modules\Reports\Models\UserBuild;
use App\Modules\Scoring\Services\ComponentScoringService;
use App\Modules\Suitability\WorkloadEvaluatorService;
use Database\Seeders\HardwareBaseSeeder;
use Database\Seeders\WorkloadRulesSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class HardwareSuitabilityAndReportsTest extends TestCase
{
    use RefreshDatabase;

    private ComponentScoringService $scoringService;

    private int $sourceId;

    private int $amdId;

    private int $intelId;

    private int $nvidiaId;

    private int $asusId;

    private int $corsairId;

    private int $samsungId;

    private int $seasonicId;

    private int $noctuaId;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(HardwareBaseSeeder::class);
        $this->seed(WorkloadRulesSeeder::class);

        $this->scoringService = app(ComponentScoringService::class);

        $this->sourceId = (int) DataSource::query()->value('id');
        $this->amdId = (int) Manufacturer::where('slug', 'amd')->value('id');
        $this->intelId = (int) Manufacturer::where('slug', 'intel')->value('id');
        $this->nvidiaId = (int) Manufacturer::where('slug', 'nvidia')->value('id');
        $this->asusId = (int) Manufacturer::where('slug', 'asus')->value('id');
        $this->corsairId = (int) Manufacturer::where('slug', 'corsair')->value('id');
        $this->samsungId = (int) Manufacturer::where('slug', 'samsung')->value('id');
        $this->seasonicId = (int) Manufacturer::where('slug', 'seasonic')->value('id');
        $this->noctuaId = (int) Manufacturer::where('slug', 'noctua')->value('id');
    }

    public function test_golden_office_build_suitability(): void
    {
        $cpu = $this->makeCpu('Core i3-14100', 'Raptor Lake Refresh', 2024, 'LGA1700', 4, 8, 3500, 4700, 60, 'DDR4,DDR5', true, 13000);
        $mobo = $this->makeMotherboard('ASUS PRIME B760M-A', 'LGA1700', 'ATX', 'DDR5', 4, 128);
        $ram = $this->makeRam('Corsair Vengeance 16GB DDR5', 'DDR5', 16, 2, 5600, 10000);
        $ssd = $this->makeStorage('Samsung 980 500GB NVMe', 'nvme', 500, 3500, 3000, 500000, 300, 6000);
        $psu = $this->makePsu('Seasonic 450W', 450);

        $response = $this->postJson('/api/v1/builder/report', [
            'component_ids' => [$cpu->id, $mobo->id, $ram->id, $ssd->id, $psu->id],
        ]);

        $response->assertOk()->assertJsonPath('success', true);
        $workloads = collect($response->json('data.workloads'))->keyBy('workload_code');

        $office = $workloads->get('office_productivity');
        $this->assertNotNull($office);
        $this->assertGreaterThanOrEqual(50.0, $office['score']);
        $this->assertContains($office['verdict'], [
            WorkloadEvaluatorService::VERDICT_ACCEPTABLE,
            WorkloadEvaluatorService::VERDICT_GOOD,
            WorkloadEvaluatorService::VERDICT_EXCELLENT,
        ]);

        $gaming4k = $workloads->get('gaming_4k');
        $this->assertNotNull($gaming4k);
        $this->assertSame(WorkloadEvaluatorService::VERDICT_NOT_RECOMMENDED, $gaming4k['verdict']);
        $this->assertNotEmpty($gaming4k['blockers']);
    }

    public function test_golden_1080p_gaming_build_suitability(): void
    {
        $build = $this->create1080pGamingBuild();

        $response = $this->postJson('/api/v1/builder/report', [
            'component_ids' => $build['ids'],
        ]);

        $response->assertOk()
            ->assertJsonStructure([
                'success',
                'data' => [
                    'meta' => ['build_hash', 'scoring_version', 'ruleset_version', 'locale', 'generated_at', 'cached'],
                    'summary' => ['overall_score', 'verdict', 'is_compatible', 'best_workloads', 'worst_workloads'],
                    'components',
                    'compatibility',
                    'power' => ['estimated_wattage', 'recommended_psu_wattage', 'psu_wattage', 'headroom_watts', 'headroom_pct', 'status'],
                    'workloads',
                    'bottlenecks',
                    'upgrades',
                    'disclaimers',
                ],
            ]);

        $workloads = collect($response->json('data.workloads'))->keyBy('workload_code');
        $gaming1080 = $workloads->get('gaming_1080p');

        $this->assertNotNull($gaming1080);
        $this->assertGreaterThanOrEqual(60.0, $gaming1080['score']);
        $this->assertContains($gaming1080['verdict'], [
            WorkloadEvaluatorService::VERDICT_ACCEPTABLE,
            WorkloadEvaluatorService::VERDICT_GOOD,
            WorkloadEvaluatorService::VERDICT_EXCELLENT,
        ]);
        $this->assertLessThanOrEqual(3, count($gaming1080['strengths']));
        $this->assertLessThanOrEqual(3, count($gaming1080['weaknesses']));
        $this->assertTrue($response->json('data.summary.is_compatible'));
    }

    public function test_golden_4k_workstation_build_suitability(): void
    {
        $build = $this->create4kWorkstationBuild();

        $response = $this->postJson('/api/v1/builder/report', [
            'component_ids' => $build['ids'],
        ]);

        $response->assertOk();
        $workloads = collect($response->json('data.workloads'))->keyBy('workload_code');

        $gaming1080 = $workloads->get('gaming_1080p');
        $gaming4k = $workloads->get('gaming_4k');
        $video4k = $workloads->get('video_editing_4k');

        $this->assertNotNull($gaming1080);
        $this->assertGreaterThanOrEqual(85.0, $gaming1080['score']);
        $this->assertSame(WorkloadEvaluatorService::VERDICT_EXCELLENT, $gaming1080['verdict']);

        $this->assertNotNull($gaming4k);
        $this->assertGreaterThanOrEqual(70.0, $gaming4k['score']);
        $this->assertContains($gaming4k['verdict'], [
            WorkloadEvaluatorService::VERDICT_GOOD,
            WorkloadEvaluatorService::VERDICT_EXCELLENT,
        ]);

        $this->assertNotNull($video4k);
        $this->assertGreaterThanOrEqual(70.0, $video4k['score']);
        $this->assertContains($video4k['verdict'], [
            WorkloadEvaluatorService::VERDICT_GOOD,
            WorkloadEvaluatorService::VERDICT_EXCELLENT,
        ]);
    }

    public function test_bottlenecked_build_detects_all_bottlenecks_with_localized_fixes(): void
    {
        // Weak CPU + high-end GPU + 8GB single-channel RAM + HDD + tight PSU + under-spec cooler
        $weakCpu = $this->makeCpu('Core i3-8100', 'Coffee Lake', 2017, 'LGA1151', 4, 4, 3600, 3600, 120, 'DDR4', true, 8000);
        $strongGpu = $this->makeGpu('GeForce RTX 4080', 'Ada Lovelace', 2022, 16, 9728, 76, 304, 2505, 320, 120000);
        $mobo = $this->makeMotherboard('ASUS B360', 'LGA1151', 'ATX', 'DDR4', 4, 64);
        $ram = $this->makeRam('Corsair 8GB Single Stick', 'DDR4', 8, 1, 2666, 3000);
        $hdd = $this->makeStorage('WD Blue 1TB HDD', 'hdd', 1000, 150, 140, 12000, 100, 4500);
        $psu = $this->makePsu('Seasonic 500W Tight', 500); // Estimated: 120 + 320 + 70 = 510W -> headroom < 15%
        $cooler = $this->makeCooler('Small Air Cooler', 'LGA1151', 80); // 80W < 120W CPU TDP

        $response = $this->postJson('/api/v1/builder/report', [
            'component_ids' => [$weakCpu->id, $strongGpu->id, $mobo->id, $ram->id, $hdd->id, $psu->id, $cooler->id],
            'locale' => 'ar',
        ]);

        $response->assertOk();
        $codes = collect($response->json('data.bottlenecks'))->pluck('code')->all();

        $this->assertContains('cpu_bottleneck', $codes);
        $this->assertContains('low_ram', $codes);
        $this->assertContains('single_channel_ram', $codes);
        $this->assertContains('slow_boot_drive', $codes);
        $this->assertContains('psu_headroom_low', $codes);
        $this->assertContains('cooler_tdp_mismatch', $codes);

        $first = $response->json('data.bottlenecks.0');
        $this->assertNotEmpty($first['message']);
        $this->assertNotEmpty($first['suggested_fix']);
        $this->assertSame($first['message_ar'], $first['message']);
        $this->assertSame($first['suggested_fix_ar'], $first['suggested_fix']);
    }

    public function test_report_is_cached_in_cache_and_build_reports_table(): void
    {
        Cache::flush();
        $build = $this->create1080pGamingBuild();

        $first = $this->postJson('/api/v1/builder/report', [
            'component_ids' => $build['ids'],
            'locale' => 'en',
        ]);

        $first->assertOk()
            ->assertJsonPath('data.meta.cached', false);

        $buildHash = $first->json('data.meta.build_hash');
        $this->assertDatabaseHas('build_reports', [
            'build_hash' => $buildHash,
            'locale' => 'en',
        ]);

        // Second request (same IDs in different order) should hit cache
        $second = $this->postJson('/api/v1/builder/report', [
            'component_ids' => array_reverse($build['ids']),
            'locale' => 'en',
        ]);

        $second->assertOk()
            ->assertJsonPath('data.meta.cached', true)
            ->assertJsonPath('data.meta.build_hash', $buildHash);

        // Flush cache only -> should still restore from build_reports table
        Cache::flush();
        $third = $this->postJson('/api/v1/builder/report', [
            'component_ids' => $build['ids'],
            'locale' => 'en',
        ]);

        $third->assertOk()
            ->assertJsonPath('data.meta.cached', true);

        $this->assertSame(1, BuildReport::where('build_hash', $buildHash)->where('locale', 'en')->count());
    }

    public function test_compare_endpoint_returns_deltas(): void
    {
        $buildA = $this->create1080pGamingBuild();
        $buildB = $this->create4kWorkstationBuild();

        $response = $this->postJson('/api/v1/builder/compare', [
            'build_a' => $buildA['ids'],
            'build_b' => $buildB['ids'],
        ]);

        $response->assertOk()
            ->assertJsonStructure([
                'success',
                'data' => [
                    'build_a',
                    'build_b',
                    'deltas' => [
                        'overall_score_delta',
                        'estimated_wattage_delta',
                        'total_msrp_usd_cents_delta',
                        'winner',
                        'workloads',
                    ],
                ],
            ]);

        $this->assertGreaterThan(0, $response->json('data.deltas.overall_score_delta'));
        $this->assertSame('build_b', $response->json('data.deltas.winner'));
    }

    public function test_upgrade_advisor_respects_budget_and_prioritizes_store_linked_parts(): void
    {
        $build = $this->create1080pGamingBuild();

        // Create two compatible GPU upgrades within budget (<= $600 = 60000 cents):
        // 1) Faster GPU WITHOUT store link
        $this->makeGpu('RTX 4070 Super NoLink', 'Ada Lovelace', 2024, 12, 7168, 56, 224, 2475, 220, 59900);

        // 2) Slightly less fast GPU WITH store link
        $linkedGpu = $this->makeGpu('RTX 4070 StoreLinked', 'Ada Lovelace', 2023, 12, 5888, 46, 184, 2475, 200, 54900);
        $this->linkStoreProduct($linkedGpu, 'RTX 4070 12GB Store Edition', 29500.00);

        // 3) Over-budget flagship GPU ($1599 = 159900 cents)
        $this->makeGpu('RTX 4090 OverBudget', 'Ada Lovelace', 2022, 24, 16384, 128, 512, 2520, 450, 159900);

        $response = $this->postJson('/api/v1/builder/upgrades', [
            'component_ids' => $build['ids'],
            'workload_code' => 'gaming_1440p',
            'budget_usd_cents' => 60000,
        ]);

        $response->assertOk();
        $recommendations = $response->json('data.recommendations');
        $this->assertNotEmpty($recommendations);

        // Store-linked compatible part within budget should be prioritized first
        $this->assertSame($linkedGpu->id, $recommendations[0]['recommended_component']['id']);
        $this->assertTrue($recommendations[0]['has_store_link']);
        $this->assertGreaterThan(0, $recommendations[0]['score_gain']);

        // Over-budget RTX 4090 must not appear
        $recommendedIds = collect($recommendations)->pluck('recommended_component.id')->all();
        $overBudgetId = HardwareComponent::where('display_name', 'RTX 4090 OverBudget')->value('id');
        $this->assertNotContains($overBudgetId, $recommendedIds);
    }

    public function test_user_builds_crud_idor_protection_and_public_share_token(): void
    {
        $owner = User::factory()->create();
        $intruder = User::factory()->create();
        $build = $this->create1080pGamingBuild();

        Sanctum::actingAs($owner);

        // Create private build
        $createRes = $this->postJson('/api/v1/builds', [
            'name' => 'My Private 1080p Rig',
            'kind' => 'custom_desktop',
            'is_public' => false,
            'items' => [
                ['slot' => 'cpu', 'component_id' => $build['cpu']->id, 'quantity' => 1],
                ['slot' => 'gpu', 'component_id' => $build['gpu']->id, 'quantity' => 1],
                ['slot' => 'motherboard', 'component_id' => $build['mobo']->id, 'quantity' => 1],
                ['slot' => 'ram', 'component_id' => $build['ram']->id, 'quantity' => 1],
                ['slot' => 'storage', 'component_id' => $build['ssd']->id, 'quantity' => 1],
                ['slot' => 'psu', 'component_id' => $build['psu']->id, 'quantity' => 1],
            ],
        ]);

        $createRes->assertStatus(201)
            ->assertJsonPath('data.name', 'My Private 1080p Rig');

        $buildId = (int) $createRes->json('data.id');
        $shareToken = (string) $createRes->json('data.share_token');
        $this->assertSame(32, strlen($shareToken));

        // Owner can view & list
        $this->getJson('/api/v1/builds')->assertOk()->assertJsonCount(1, 'data');
        $this->getJson("/api/v1/builds/{$buildId}")->assertOk();

        // Intruder gets 403 IDOR on show, update, delete
        Sanctum::actingAs($intruder);
        $this->getJson("/api/v1/builds/{$buildId}")->assertStatus(403);
        $this->putJson("/api/v1/builds/{$buildId}", ['name' => 'Hacked'])->assertStatus(403);
        $this->deleteJson("/api/v1/builds/{$buildId}")->assertStatus(403);

        // Private share token returns 403 to intruder
        $this->getJson("/api/v1/builder/reports/{$shareToken}")->assertStatus(403);

        // Owner makes build public
        Sanctum::actingAs($owner);
        $this->putJson("/api/v1/builds/{$buildId}", ['is_public' => true])->assertOk();

        // Public share token works even as guest (no auth header)
        $this->app['auth']->forgetGuards();
        $publicRes = $this->getJson("/api/v1/builder/reports/{$shareToken}");
        $publicRes->assertOk()
            ->assertJsonPath('data.build.id', $buildId)
            ->assertJsonPath('data.build.is_public', true);

        // Owner can delete
        Sanctum::actingAs($owner);
        $this->deleteJson("/api/v1/builds/{$buildId}")->assertOk();
        $this->assertNull(UserBuild::find($buildId));
    }

    /**
     * @return array{ids: array<int, int>, cpu: HardwareComponent, gpu: HardwareComponent, mobo: HardwareComponent, ram: HardwareComponent, ssd: HardwareComponent, psu: HardwareComponent}
     */
    private function create1080pGamingBuild(): array
    {
        $cpu = $this->makeCpu('Ryzen 5 7600X', 'Zen 4', 2022, 'AM5', 6, 12, 4700, 5300, 105, 'DDR5', true, 24900);
        $gpu = $this->makeGpu('GeForce RTX 4060', 'Ada Lovelace', 2023, 8, 3072, 24, 96, 2460, 115, 29900);
        $mobo = $this->makeMotherboard('ASUS TUF B650-PLUS', 'AM5', 'ATX', 'DDR5', 4, 128);
        $ram = $this->makeRam('Corsair 16GB DDR5-6000', 'DDR5', 16, 2, 6000, 8900);
        $ssd = $this->makeStorage('Samsung 980 Pro 1TB', 'nvme', 1000, 7000, 5000, 1000000, 600, 9900);
        $psu = $this->makePsu('Seasonic 650W Gold', 650);

        return [
            'ids' => [$cpu->id, $gpu->id, $mobo->id, $ram->id, $ssd->id, $psu->id],
            'cpu' => $cpu,
            'gpu' => $gpu,
            'mobo' => $mobo,
            'ram' => $ram,
            'ssd' => $ssd,
            'psu' => $psu,
        ];
    }

    /**
     * @return array{ids: array<int, int>}
     */
    private function create4kWorkstationBuild(): array
    {
        $cpu = $this->makeCpu('Ryzen 9 9950X', 'Zen 5', 2024, 'AM5', 16, 32, 4300, 5700, 170, 'DDR5', true, 64900);
        $gpu = $this->makeGpu('GeForce RTX 4090', 'Ada Lovelace', 2022, 24, 16384, 128, 512, 2520, 450, 159900);
        $mobo = $this->makeMotherboard('ASUS ROG X670E', 'AM5', 'ATX', 'DDR5', 4, 192);
        $ram = $this->makeRam('Corsair 64GB DDR5-6400', 'DDR5', 64, 2, 6400, 24900);
        $ssd = $this->makeStorage('Samsung 990 Pro 2TB', 'nvme', 2000, 7450, 6900, 1400000, 1200, 16900);
        $psu = $this->makePsu('Seasonic 1000W Platinum', 1000);
        $cooler = $this->makeCooler('Noctua NH-D15', 'AM5', 220);

        return [
            'ids' => [$cpu->id, $gpu->id, $mobo->id, $ram->id, $ssd->id, $psu->id, $cooler->id],
        ];
    }

    private function makeCpu(
        string $name,
        string $arch,
        int $year,
        string $socket,
        int $cores,
        int $threads,
        int $baseClock,
        int $boostClock,
        int $tdp,
        string $memTypes,
        bool $hasIgpu,
        int $msrpCents
    ): HardwareComponent {
        $typeId = (int) ComponentType::where('code', 'cpu')->value('id');
        $mfrId = str_contains($name, 'Ryzen') ? $this->amdId : $this->intelId;

        $component = HardwareComponent::create([
            'type_id' => $typeId,
            'manufacturer_id' => $mfrId,
            'model' => $name,
            'display_name' => $name,
            'slug' => Str::slug($name).'-'.Str::random(5),
            'architecture' => $arch,
            'release_year' => $year,
            'msrp_usd_cents' => $msrpCents,
            'data_status' => 'verified',
            'source_id' => $this->sourceId,
        ]);

        CpuSpec::create([
            'component_id' => $component->id,
            'manufacturer_id' => $mfrId,
            'release_year' => $year,
            'socket' => $socket,
            'cores' => $cores,
            'threads' => $threads,
            'base_clock_mhz' => $baseClock,
            'boost_clock_mhz' => $boostClock,
            'tdp_w' => $tdp,
            'memory_types' => $memTypes,
            'max_memory_gb' => 128,
            'has_igpu' => $hasIgpu,
        ]);

        $this->scoringService->scoreComponent($component);

        return $component;
    }

    private function makeGpu(
        string $name,
        string $arch,
        int $year,
        float $vramGb,
        int $shaders,
        int $rtCores,
        int $tensorCores,
        int $boostClock,
        int $tdp,
        int $msrpCents
    ): HardwareComponent {
        $typeId = (int) ComponentType::where('code', 'gpu')->value('id');

        $component = HardwareComponent::create([
            'type_id' => $typeId,
            'manufacturer_id' => $this->nvidiaId,
            'model' => $name,
            'display_name' => $name,
            'slug' => Str::slug($name).'-'.Str::random(5),
            'architecture' => $arch,
            'release_year' => $year,
            'msrp_usd_cents' => $msrpCents,
            'data_status' => 'verified',
            'source_id' => $this->sourceId,
        ]);

        GpuSpec::create([
            'component_id' => $component->id,
            'manufacturer_id' => $this->nvidiaId,
            'release_year' => $year,
            'vram_gb' => $vramGb,
            'shader_units' => $shaders,
            'rt_cores' => $rtCores,
            'tensor_cores' => $tensorCores,
            'boost_clock_mhz' => $boostClock,
            'tdp_w' => $tdp,
            'length_mm' => 260,
            'is_integrated' => false,
            'video_encoders' => 'NVENC',
            'max_displays' => 4,
        ]);

        $this->scoringService->scoreComponent($component);

        return $component;
    }

    private function makeMotherboard(
        string $name,
        string $socket,
        string $formFactor,
        string $memoryType,
        int $memorySlots,
        int $maxMemoryGb
    ): HardwareComponent {
        $typeId = (int) ComponentType::where('code', 'motherboard')->value('id');

        $component = HardwareComponent::create([
            'type_id' => $typeId,
            'manufacturer_id' => $this->asusId,
            'model' => $name,
            'display_name' => $name,
            'slug' => Str::slug($name).'-'.Str::random(5),
            'release_year' => 2023,
            'msrp_usd_cents' => 17900,
            'data_status' => 'verified',
            'source_id' => $this->sourceId,
        ]);

        MotherboardSpec::create([
            'component_id' => $component->id,
            'manufacturer_id' => $this->asusId,
            'release_year' => 2023,
            'socket' => $socket,
            'form_factor' => $formFactor,
            'memory_type' => $memoryType,
            'memory_slots' => $memorySlots,
            'max_memory_gb' => $maxMemoryGb,
        ]);

        return $component;
    }

    private function makeRam(
        string $name,
        string $type,
        int $capacityGb,
        int $modules,
        int $speedMts,
        int $msrpCents
    ): HardwareComponent {
        $typeId = (int) ComponentType::where('code', 'ram')->value('id');

        $component = HardwareComponent::create([
            'type_id' => $typeId,
            'manufacturer_id' => $this->corsairId,
            'model' => $name,
            'display_name' => $name,
            'slug' => Str::slug($name).'-'.Str::random(5),
            'release_year' => 2023,
            'msrp_usd_cents' => $msrpCents,
            'data_status' => 'verified',
            'source_id' => $this->sourceId,
        ]);

        RamSpec::create([
            'component_id' => $component->id,
            'manufacturer_id' => $this->corsairId,
            'release_year' => 2023,
            'type' => $type,
            'capacity_gb' => $capacityGb,
            'modules' => $modules,
            'speed_mts' => $speedMts,
            'form_factor' => 'DIMM',
        ]);

        $this->scoringService->scoreComponent($component);

        return $component;
    }

    private function makeStorage(
        string $name,
        string $kind,
        int $capacityGb,
        int $seqRead,
        int $seqWrite,
        int $randRead,
        int $tbw,
        int $msrpCents
    ): HardwareComponent {
        $typeId = (int) ComponentType::where('code', 'storage')->value('id');

        $component = HardwareComponent::create([
            'type_id' => $typeId,
            'manufacturer_id' => $this->samsungId,
            'model' => $name,
            'display_name' => $name,
            'slug' => Str::slug($name).'-'.Str::random(5),
            'release_year' => 2023,
            'msrp_usd_cents' => $msrpCents,
            'data_status' => 'verified',
            'source_id' => $this->sourceId,
        ]);

        StorageSpec::create([
            'component_id' => $component->id,
            'manufacturer_id' => $this->samsungId,
            'release_year' => 2023,
            'kind' => $kind,
            'capacity_gb' => $capacityGb,
            'seq_read_mbs' => $seqRead,
            'seq_write_mbs' => $seqWrite,
            'rand_read_iops' => $randRead,
            'endurance_tbw' => $tbw,
        ]);

        $this->scoringService->scoreComponent($component);

        return $component;
    }

    private function makePsu(string $name, int $wattage): HardwareComponent
    {
        $typeId = (int) ComponentType::where('code', 'psu')->value('id');

        $component = HardwareComponent::create([
            'type_id' => $typeId,
            'manufacturer_id' => $this->seasonicId,
            'model' => $name,
            'display_name' => $name,
            'slug' => Str::slug($name).'-'.Str::random(5),
            'release_year' => 2023,
            'msrp_usd_cents' => 9900,
            'data_status' => 'verified',
            'source_id' => $this->sourceId,
        ]);

        PsuSpec::create([
            'component_id' => $component->id,
            'manufacturer_id' => $this->seasonicId,
            'release_year' => 2023,
            'wattage' => $wattage,
            'efficiency_rating' => '80+ Gold',
        ]);

        return $component;
    }

    private function makeCooler(string $name, string $socketSupport, int $tdpRatingW): HardwareComponent
    {
        $typeId = (int) ComponentType::where('code', 'cooler')->value('id');

        $component = HardwareComponent::create([
            'type_id' => $typeId,
            'manufacturer_id' => $this->noctuaId,
            'model' => $name,
            'display_name' => $name,
            'slug' => Str::slug($name).'-'.Str::random(5),
            'release_year' => 2023,
            'msrp_usd_cents' => 7900,
            'data_status' => 'verified',
            'source_id' => $this->sourceId,
        ]);

        CoolerSpec::create([
            'component_id' => $component->id,
            'manufacturer_id' => $this->noctuaId,
            'release_year' => 2023,
            'kind' => 'air',
            'socket_support' => $socketSupport,
            'height_mm' => 155,
            'tdp_rating_w' => $tdpRatingW,
        ]);

        return $component;
    }

    private function linkStoreProduct(HardwareComponent $component, string $productName, float $price): void
    {
        $category = Category::firstOrCreate(
            ['slug' => 'graphics-cards'],
            ['name_en' => 'Graphics Cards', 'name_ar' => 'كروت الشاشة', 'is_active' => true]
        );

        $brand = Brand::firstOrCreate(
            ['slug' => 'nvidia'],
            ['name' => 'NVIDIA', 'is_active' => true]
        );

        $product = Product::create([
            'category_id' => $category->id,
            'brand_id' => $brand->id,
            'name_en' => $productName,
            'name_ar' => $productName,
            'slug' => Str::slug($productName).'-'.Str::random(5),
            'sku' => 'SKU-'.Str::upper(Str::random(8)),
            'base_price_piastres' => (int) ($price * 100),
            'is_active' => true,
        ]);

        StoreProductHardwareLink::create([
            'store_product_id' => $product->id,
            'hardware_component_id' => $component->id,
            'is_primary' => true,
        ]);
    }
}

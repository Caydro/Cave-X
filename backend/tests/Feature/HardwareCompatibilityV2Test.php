<?php

namespace Tests\Feature;

use App\Modules\Compatibility\Rules\CaseMotherboardFormFactorRule;
use App\Modules\Compatibility\Rules\CompatibilityCheckResult;
use App\Modules\Compatibility\Rules\CoolerCaseAndSocketRule;
use App\Modules\Compatibility\Rules\CpuMotherboardSocketRule;
use App\Modules\Compatibility\Rules\CpuRamSupportRule;
use App\Modules\Compatibility\Rules\GpuCaseClearanceRule;
use App\Modules\Compatibility\Rules\PsuWattageHeadroomRule;
use App\Modules\Compatibility\Rules\RamMotherboardTypeAndCapacityRule;
use App\Modules\HardwareCatalog\Models\CaseSpec;
use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\CoolerSpec;
use App\Modules\HardwareCatalog\Models\CpuSpec;
use App\Modules\HardwareCatalog\Models\GpuSpec;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\Manufacturer;
use App\Modules\HardwareCatalog\Models\MotherboardSpec;
use App\Modules\HardwareCatalog\Models\PsuSpec;
use App\Modules\HardwareCatalog\Models\RamSpec;
use Database\Seeders\HardwareBaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Str;
use Tests\TestCase;

class HardwareCompatibilityV2Test extends TestCase
{
    use RefreshDatabase;

    private int $manufacturerId;

    /** @var array<string, int> */
    private array $typeIds = [];

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        $this->seed(HardwareBaseSeeder::class);

        $this->manufacturerId = (int) Manufacturer::query()->value('id');
        $this->typeIds = ComponentType::query()
            ->pluck('id', 'code')
            ->map(fn ($id): int => (int) $id)
            ->all();
    }

    public function test_cpu_motherboard_socket_rule_covers_ok_error_and_unknown(): void
    {
        $rule = new CpuMotherboardSocketRule;

        $cpuAm5 = $this->makeComponent('cpu', 'Ryzen 7 7800X3D', ['socket' => 'AM5', 'tdp_w' => 120]);
        $moboAm5 = $this->makeComponent('motherboard', 'B650 Tomahawk', ['socket' => 'AM5']);
        $moboLga = $this->makeComponent('motherboard', 'Z790 Hero', ['socket' => 'LGA1700']);
        $moboUnknown = $this->makeComponent('motherboard', 'Unknown Socket Board', ['socket' => null]);

        $ok = $rule->evaluate(['cpu' => $cpuAm5, 'motherboard' => $moboAm5]);
        $this->assertNotNull($ok);
        $this->assertSame(CompatibilityCheckResult::STATUS_OK, $ok->status);
        $this->assertSame('cpu_motherboard_socket_match', $ok->code);

        $error = $rule->evaluate(['cpu' => $cpuAm5, 'motherboard' => $moboLga]);
        $this->assertNotNull($error);
        $this->assertSame(CompatibilityCheckResult::STATUS_ERROR, $error->status);
        $this->assertSame('cpu_motherboard_socket_mismatch', $error->code);

        $unknown = $rule->evaluate(['cpu' => $cpuAm5, 'motherboard' => $moboUnknown]);
        $this->assertNotNull($unknown);
        $this->assertSame(CompatibilityCheckResult::STATUS_UNKNOWN, $unknown->status);
        $this->assertSame('cpu_motherboard_socket_unknown', $unknown->code);
    }

    public function test_ram_motherboard_type_and_capacity_rule_covers_all_statuses(): void
    {
        $rule = new RamMotherboardTypeAndCapacityRule;

        $moboDdr5 = $this->makeComponent('motherboard', 'X670E', [
            'memory_type' => 'DDR5',
            'memory_slots' => 4,
            'max_memory_gb' => 128,
            'max_memory_speed' => 6400,
        ]);

        $ramOk = $this->makeComponent('ram', 'DDR5 32GB 6000', [
            'type' => 'DDR5',
            'form_factor' => 'DIMM',
            'capacity_gb' => 32,
            'modules' => 2,
            'speed_mts' => 6000,
        ]);
        $ramFast = $this->makeComponent('ram', 'DDR5 32GB 7200', [
            'type' => 'DDR5',
            'form_factor' => 'DIMM',
            'capacity_gb' => 32,
            'modules' => 2,
            'speed_mts' => 7200,
        ]);
        $ramDdr4 = $this->makeComponent('ram', 'DDR4 32GB', [
            'type' => 'DDR4',
            'form_factor' => 'DIMM',
            'capacity_gb' => 32,
            'modules' => 2,
        ]);
        $ramSodimm = $this->makeComponent('ram', 'DDR5 SODIMM', [
            'type' => 'DDR5',
            'form_factor' => 'SODIMM',
            'capacity_gb' => 32,
            'modules' => 2,
        ]);
        $ramTooBig = $this->makeComponent('ram', 'DDR5 256GB', [
            'type' => 'DDR5',
            'form_factor' => 'DIMM',
            'capacity_gb' => 256,
            'modules' => 4,
        ]);
        $ramUnknownCap = $this->makeComponent('ram', 'DDR5 Unknown Cap', [
            'type' => 'DDR5',
            'form_factor' => 'DIMM',
            'capacity_gb' => null,
            'modules' => 2,
        ]);

        $this->assertSame(CompatibilityCheckResult::STATUS_OK, $rule->evaluate(['ram' => $ramOk, 'motherboard' => $moboDdr5])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_WARNING, $rule->evaluate(['ram' => $ramFast, 'motherboard' => $moboDdr5])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_ERROR, $rule->evaluate(['ram' => $ramDdr4, 'motherboard' => $moboDdr5])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_ERROR, $rule->evaluate(['ram' => $ramSodimm, 'motherboard' => $moboDdr5])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_ERROR, $rule->evaluate(['ram' => $ramTooBig, 'motherboard' => $moboDdr5])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_UNKNOWN, $rule->evaluate(['ram' => $ramUnknownCap, 'motherboard' => $moboDdr5])?->status);
    }

    public function test_cpu_ram_support_rule_covers_all_statuses(): void
    {
        $rule = new CpuRamSupportRule;

        $cpuHybrid = $this->makeComponent('cpu', 'Core i5-14600K', [
            'memory_types' => 'DDR4,DDR5',
            'max_memory_gb' => 192,
            'max_memory_speed_mts' => 5600,
        ]);
        $cpuUnknown = $this->makeComponent('cpu', 'CPU Unknown Mem', [
            'memory_types' => null,
        ]);

        $ramOk = $this->makeComponent('ram', 'DDR5 5600', ['type' => 'DDR5', 'capacity_gb' => 32, 'speed_mts' => 5600]);
        $ramWarn = $this->makeComponent('ram', 'DDR5 6400', ['type' => 'DDR5', 'capacity_gb' => 32, 'speed_mts' => 6400]);
        $ramErr = $this->makeComponent('ram', 'DDR3 16GB', ['type' => 'DDR3', 'capacity_gb' => 16, 'speed_mts' => 1600]);

        $this->assertSame(CompatibilityCheckResult::STATUS_OK, $rule->evaluate(['cpu' => $cpuHybrid, 'ram' => $ramOk])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_WARNING, $rule->evaluate(['cpu' => $cpuHybrid, 'ram' => $ramWarn])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_ERROR, $rule->evaluate(['cpu' => $cpuHybrid, 'ram' => $ramErr])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_UNKNOWN, $rule->evaluate(['cpu' => $cpuUnknown, 'ram' => $ramOk])?->status);
    }

    public function test_case_motherboard_form_factor_rule_covers_ok_error_and_unknown(): void
    {
        $rule = new CaseMotherboardFormFactorRule;

        $caseCompact = $this->makeComponent('case', 'Meshify Mini', ['form_factors_supported' => 'mATX, Mini-ITX']);
        $caseUnknown = $this->makeComponent('case', 'Case Unknown FF', ['form_factors_supported' => null]);

        $moboMatx = $this->makeComponent('motherboard', 'B650M', ['form_factor' => 'mATX']);
        $moboAtx = $this->makeComponent('motherboard', 'X670 ATX', ['form_factor' => 'ATX']);

        $this->assertSame(CompatibilityCheckResult::STATUS_OK, $rule->evaluate(['case' => $caseCompact, 'motherboard' => $moboMatx])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_ERROR, $rule->evaluate(['case' => $caseCompact, 'motherboard' => $moboAtx])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_UNKNOWN, $rule->evaluate(['case' => $caseUnknown, 'motherboard' => $moboMatx])?->status);
    }

    public function test_gpu_case_clearance_rule_covers_all_statuses(): void
    {
        $rule = new GpuCaseClearanceRule;

        $case = $this->makeComponent('case', 'Mid Tower', ['max_gpu_length_mm' => 340]);
        $gpuOk = $this->makeComponent('gpu', 'GPU 300mm', ['length_mm' => 300]);
        $gpuTight = $this->makeComponent('gpu', 'GPU 335mm', ['length_mm' => 335]);
        $gpuTooLong = $this->makeComponent('gpu', 'GPU 360mm', ['length_mm' => 360]);
        $gpuUnknown = $this->makeComponent('gpu', 'GPU Unknown', ['length_mm' => null]);

        $this->assertSame(CompatibilityCheckResult::STATUS_OK, $rule->evaluate(['gpu' => $gpuOk, 'case' => $case])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_WARNING, $rule->evaluate(['gpu' => $gpuTight, 'case' => $case])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_ERROR, $rule->evaluate(['gpu' => $gpuTooLong, 'case' => $case])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_UNKNOWN, $rule->evaluate(['gpu' => $gpuUnknown, 'case' => $case])?->status);
    }

    public function test_cooler_case_and_socket_rule_covers_all_statuses(): void
    {
        $rule = new CoolerCaseAndSocketRule;

        $cpu = $this->makeComponent('cpu', 'Ryzen 9', ['socket' => 'AM5', 'tdp_w' => 170]);
        $case = $this->makeComponent('case', 'Tower 165', ['max_cooler_height_mm' => 165]);

        $coolerOk = $this->makeComponent('cooler', 'Air 155', ['kind' => 'air', 'socket_support' => 'AM4, AM5, LGA1700', 'height_mm' => 155, 'tdp_rating_w' => 220]);
        $coolerTight = $this->makeComponent('cooler', 'Air 162', ['kind' => 'air', 'socket_support' => 'AM5', 'height_mm' => 162, 'tdp_rating_w' => 220]);
        $coolerTooTall = $this->makeComponent('cooler', 'Air 170', ['kind' => 'air', 'socket_support' => 'AM5', 'height_mm' => 170, 'tdp_rating_w' => 220]);
        $coolerBadSocket = $this->makeComponent('cooler', 'Intel Only', ['kind' => 'air', 'socket_support' => 'LGA1700', 'height_mm' => 150, 'tdp_rating_w' => 220]);
        $coolerUnknown = $this->makeComponent('cooler', 'Unknown Cooler', ['kind' => 'air', 'socket_support' => null, 'height_mm' => null]);

        $this->assertSame(CompatibilityCheckResult::STATUS_OK, $rule->evaluate(['cooler' => $coolerOk, 'cpu' => $cpu, 'case' => $case])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_WARNING, $rule->evaluate(['cooler' => $coolerTight, 'cpu' => $cpu, 'case' => $case])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_ERROR, $rule->evaluate(['cooler' => $coolerTooTall, 'cpu' => $cpu, 'case' => $case])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_ERROR, $rule->evaluate(['cooler' => $coolerBadSocket, 'cpu' => $cpu, 'case' => $case])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_UNKNOWN, $rule->evaluate(['cooler' => $coolerUnknown, 'cpu' => $cpu, 'case' => $case])?->status);
    }

    public function test_psu_wattage_headroom_rule_covers_all_statuses(): void
    {
        $rule = new PsuWattageHeadroomRule;

        // 120 + 250 + 70 = 440W estimated; 1.25x = 550W recommended
        $cpu = $this->makeComponent('cpu', 'CPU 120W', ['tdp_w' => 120]);
        $gpu = $this->makeComponent('gpu', 'GPU 250W', ['tdp_w' => 250, 'is_integrated' => false]);
        $gpuUnknown = $this->makeComponent('gpu', 'GPU Unknown TDP', ['tdp_w' => null, 'is_integrated' => false]);

        $psuOk = $this->makeComponent('psu', 'PSU 750W', ['wattage' => 750]);
        $psuWarn = $this->makeComponent('psu', 'PSU 500W', ['wattage' => 500]);
        $psuErr = $this->makeComponent('psu', 'PSU 400W', ['wattage' => 400]);
        $psuUnknown = $this->makeComponent('psu', 'PSU Unknown', ['wattage' => null]);

        $this->assertSame(CompatibilityCheckResult::STATUS_OK, $rule->evaluate(['psu' => $psuOk, 'cpu' => $cpu, 'gpu' => $gpu])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_WARNING, $rule->evaluate(['psu' => $psuWarn, 'cpu' => $cpu, 'gpu' => $gpu])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_ERROR, $rule->evaluate(['psu' => $psuErr, 'cpu' => $cpu, 'gpu' => $gpu])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_UNKNOWN, $rule->evaluate(['psu' => $psuUnknown, 'cpu' => $cpu, 'gpu' => $gpu])?->status);
        $this->assertSame(CompatibilityCheckResult::STATUS_UNKNOWN, $rule->evaluate(['psu' => $psuOk, 'cpu' => $cpu, 'gpu' => $gpuUnknown])?->status);
    }

    public function test_sql_compatibility_scope_filters_candidates_and_paginates_with_cursor(): void
    {
        $moboAm5 = $this->makeComponent('motherboard', 'AM5 Board', [
            'socket' => 'AM5',
            'form_factor' => 'ATX',
            'memory_type' => 'DDR5',
            'max_memory_gb' => 128,
        ]);

        // Compatible CPUs (5 AM5 CPUs) and incompatible CPUs (3 LGA1700 CPUs)
        $expectedCpuIds = [];
        for ($i = 1; $i <= 5; $i++) {
            $expectedCpuIds[] = $this->makeComponent('cpu', "Ryzen AM5 #{$i}", [
                'socket' => 'AM5',
                'memory_types' => 'DDR5',
                'tdp_w' => 105,
            ], 2024)->id;
        }
        for ($i = 1; $i <= 3; $i++) {
            $this->makeComponent('cpu', "Intel LGA1700 #{$i}", [
                'socket' => 'LGA1700',
                'memory_types' => 'DDR4,DDR5',
                'tdp_w' => 125,
            ], 2024);
        }

        // Paginate across 2 pages (limit=3 -> 3 + 2 = 5)
        $collectedIds = [];
        $cursor = null;
        do {
            $url = "/api/v1/builder/components/cpu?compatible_with[]={$moboAm5->id}&limit=3"
                .($cursor ? '&cursor='.urlencode($cursor) : '');
            $response = $this->getJson($url)->assertOk();

            foreach ($response->json('data') as $item) {
                $collectedIds[] = $item['id'];
            }

            $cursor = $response->json('meta.next_cursor');
        } while ($response->json('meta.has_more'));

        sort($expectedCpuIds);
        sort($collectedIds);
        $this->assertSame($expectedCpuIds, $collectedIds);

        // Tampered cursor returns 422
        $firstPage = $this->getJson("/api/v1/builder/components/cpu?compatible_with[]={$moboAm5->id}&limit=3")->assertOk();
        $tampered = $firstPage->json('meta.next_cursor').'bad';
        $this->getJson('/api/v1/builder/components/cpu?cursor='.urlencode($tampered))
            ->assertStatus(422)
            ->assertJsonValidationErrors(['cursor']);
    }

    public function test_sql_compatibility_scope_covers_ram_case_gpu_cooler_and_psu_filters(): void
    {
        $cpu = $this->makeComponent('cpu', 'Ryzen 7 7700X', ['socket' => 'AM5', 'memory_types' => 'DDR5', 'tdp_w' => 105]);
        $mobo = $this->makeComponent('motherboard', 'B650 ATX', ['socket' => 'AM5', 'form_factor' => 'ATX', 'memory_type' => 'DDR5', 'max_memory_gb' => 128]);
        $case = $this->makeComponent('case', 'Mid ATX Case', ['form_factors_supported' => 'ATX, mATX', 'max_gpu_length_mm' => 330, 'max_cooler_height_mm' => 160]);
        $gpuOk = $this->makeComponent('gpu', 'RTX 4070', ['length_mm' => 300, 'tdp_w' => 200]);
        $this->makeComponent('gpu', 'RTX 4090 Long', ['length_mm' => 355, 'tdp_w' => 450]);

        // RAM: must match DDR5, DIMM, <= 128GB
        $ramOk = $this->makeComponent('ram', 'DDR5 32GB DIMM', ['type' => 'DDR5', 'form_factor' => 'DIMM', 'capacity_gb' => 32]);
        $this->makeComponent('ram', 'DDR4 32GB DIMM', ['type' => 'DDR4', 'form_factor' => 'DIMM', 'capacity_gb' => 32]);
        $this->makeComponent('ram', 'DDR5 32GB SODIMM', ['type' => 'DDR5', 'form_factor' => 'SODIMM', 'capacity_gb' => 32]);
        $this->makeComponent('ram', 'DDR5 256GB DIMM', ['type' => 'DDR5', 'form_factor' => 'DIMM', 'capacity_gb' => 256]);

        $ramRes = $this->getJson("/api/v1/builder/components/ram?compatible_with[]={$cpu->id},{$mobo->id}")->assertOk();
        $this->assertSame([$ramOk->id], array_column($ramRes->json('data'), 'id'));

        // GPU: must fit case <= 330mm
        $gpuRes = $this->getJson("/api/v1/builder/components/gpu?compatible_with[]={$case->id}")->assertOk();
        $this->assertSame([$gpuOk->id], array_column($gpuRes->json('data'), 'id'));

        // Cooler: must support AM5 and height <= 160mm (or AIO with null height)
        $coolerAirOk = $this->makeComponent('cooler', 'Air 155', ['kind' => 'air', 'socket_support' => 'AM4, AM5', 'height_mm' => 155]);
        $coolerAioOk = $this->makeComponent('cooler', 'AIO 240', ['kind' => 'aio', 'socket_support' => 'AM5, LGA1700', 'height_mm' => null]);
        $this->makeComponent('cooler', 'Air 170', ['kind' => 'air', 'socket_support' => 'AM5', 'height_mm' => 170]);
        $this->makeComponent('cooler', 'Intel Cooler', ['kind' => 'air', 'socket_support' => 'LGA1700', 'height_mm' => 150]);

        $coolerRes = $this->getJson("/api/v1/builder/components/cooler?compatible_with[]={$cpu->id}&compatible_with[]={$case->id}")->assertOk();
        $coolerIds = array_column($coolerRes->json('data'), 'id');
        sort($coolerIds);
        $expectedCoolers = [$coolerAirOk->id, $coolerAioOk->id];
        sort($expectedCoolers);
        $this->assertSame($expectedCoolers, $coolerIds);

        // PSU: 105 + 200 + 70 = 375W minimum
        $psuOk = $this->makeComponent('psu', 'PSU 650W', ['wattage' => 650]);
        $this->makeComponent('psu', 'PSU 300W', ['wattage' => 300]);

        $psuRes = $this->getJson("/api/v1/builder/components/psu?compatible_with[]={$cpu->id},{$gpuOk->id}")->assertOk();
        $this->assertSame([$psuOk->id], array_column($psuRes->json('data'), 'id'));

        // Case: must support ATX motherboard and 300mm GPU
        $this->makeComponent('case', 'Mini-ITX Only', ['form_factors_supported' => 'Mini-ITX', 'max_gpu_length_mm' => 320, 'max_cooler_height_mm' => 160]);
        $caseRes = $this->getJson("/api/v1/builder/components/case?compatible_with[]={$mobo->id},{$gpuOk->id}")->assertOk();
        $this->assertSame([$case->id], array_column($caseRes->json('data'), 'id'));
    }

    public function test_post_builder_check_endpoint_returns_full_report(): void
    {
        $cpu = $this->makeComponent('cpu', 'Ryzen 7 7800X3D', ['socket' => 'AM5', 'memory_types' => 'DDR5', 'max_memory_gb' => 128, 'tdp_w' => 120]);
        $mobo = $this->makeComponent('motherboard', 'B650 Tomahawk', ['socket' => 'AM5', 'form_factor' => 'ATX', 'memory_type' => 'DDR5', 'memory_slots' => 4, 'max_memory_gb' => 128, 'max_memory_speed' => 6400]);
        $ram = $this->makeComponent('ram', '32GB DDR5', ['type' => 'DDR5', 'form_factor' => 'DIMM', 'capacity_gb' => 32, 'modules' => 2, 'speed_mts' => 6000]);
        $gpu = $this->makeComponent('gpu', 'RTX 4070', ['length_mm' => 280, 'tdp_w' => 200, 'is_integrated' => false]);
        $case = $this->makeComponent('case', 'ATX Case', ['form_factors_supported' => 'ATX, mATX', 'max_gpu_length_mm' => 340, 'max_cooler_height_mm' => 165]);
        $cooler = $this->makeComponent('cooler', 'Air Cooler', ['kind' => 'air', 'socket_support' => 'AM4, AM5', 'height_mm' => 155, 'tdp_rating_w' => 220]);
        $psu = $this->makeComponent('psu', 'PSU 750W', ['wattage' => 750]);

        $response = $this->postJson('/api/v1/builder/check', [
            'component_ids' => [$cpu->id, $mobo->id, $ram->id, $gpu->id, $case->id, $cooler->id, $psu->id],
        ])->assertOk();

        $response->assertJsonPath('success', true)
            ->assertJsonPath('data.overall_status', 'ok')
            ->assertJsonPath('data.is_compatible', true)
            ->assertJsonPath('data.estimated_wattage', 390)
            ->assertJsonPath('data.summary.ok', 7)
            ->assertJsonPath('data.summary.error', 0)
            ->assertJsonPath('data.summary.unknown', 0)
            ->assertJsonCount(7, 'data.checks');

        // Missing spec must yield overall_status = 'unknown'
        $moboMissing = $this->makeComponent('motherboard', 'Unknown Mobo', ['socket' => null]);
        $this->postJson('/api/v1/builder/check', [
            'component_ids' => [$cpu->id, $moboMissing->id],
        ])->assertOk()
            ->assertJsonPath('data.overall_status', 'unknown')
            ->assertJsonPath('data.checks.0.status', 'unknown');

        // Validation failure
        $this->postJson('/api/v1/builder/check', ['component_ids' => []])
            ->assertStatus(422);
    }

    /**
     * @param  array<string, mixed>  $specAttributes
     */
    private function makeComponent(string $typeCode, string $name, array $specAttributes = [], int $year = 2024): HardwareComponent
    {
        $component = HardwareComponent::create([
            'type_id' => $this->typeIds[$typeCode],
            'manufacturer_id' => $this->manufacturerId,
            'family' => $typeCode,
            'model' => $name,
            'display_name' => $name,
            'slug' => Str::slug($name).'-'.Str::lower(Str::random(6)),
            'release_year' => $year,
            'completeness_score' => 80,
            'data_status' => 'verified',
        ]);

        $base = [
            'component_id' => $component->id,
            'manufacturer_id' => $this->manufacturerId,
            'release_year' => $year,
        ];

        match ($typeCode) {
            'cpu' => CpuSpec::create(array_merge($base, $specAttributes)),
            'gpu' => GpuSpec::create(array_merge($base, $specAttributes)),
            'motherboard' => MotherboardSpec::create(array_merge($base, $specAttributes)),
            'ram' => RamSpec::create(array_merge($base, $specAttributes)),
            'psu' => PsuSpec::create(array_merge($base, $specAttributes)),
            'case' => CaseSpec::create(array_merge($base, $specAttributes)),
            'cooler' => CoolerSpec::create(array_merge($base, $specAttributes)),
            default => null,
        };

        return $component;
    }
}

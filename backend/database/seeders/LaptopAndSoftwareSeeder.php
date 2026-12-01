<?php

namespace Database\Seeders;

use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\CpuSpec;
use App\Modules\HardwareCatalog\Models\GpuSpec;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\LaptopConfiguration;
use App\Modules\HardwareCatalog\Models\LaptopModel;
use App\Modules\HardwareCatalog\Models\Manufacturer;
use App\Modules\Scoring\Services\ComponentScoringService;
use App\Modules\Suitability\Models\SoftwareRequirement;
use App\Modules\Suitability\Models\SoftwareTitle;
use App\Modules\Suitability\Models\WorkloadProfile;
use Illuminate\Database\Seeder;

class LaptopAndSoftwareSeeder extends Seeder
{
    public function run(): void
    {
        if (ComponentType::query()->count() === 0) {
            $this->call(HardwareBaseSeeder::class);
        }

        $scoringService = app(ComponentScoringService::class);

        $types = ComponentType::query()->pluck('id', 'code');
        $cpuTypeId = (int) $types->get('cpu');
        $gpuTypeId = (int) $types->get('gpu');
        $laptopTypeId = (int) $types->get('laptop');

        $manufacturers = $this->seedManufacturers();
        $cpus = $this->seedMobileCpus($cpuTypeId, $manufacturers, $scoringService);
        $gpus = $this->seedMobileGpus($gpuTypeId, $manufacturers, $scoringService);

        $this->seedLaptops($laptopTypeId, $manufacturers, $cpus, $gpus);
        $this->seedSoftwareTitles();
    }

    /**
     * @return array<string, Manufacturer>
     */
    private function seedManufacturers(): array
    {
        $defs = [
            'asus' => 'ASUS',
            'lenovo' => 'Lenovo',
            'apple' => 'Apple',
            'dell' => 'Dell',
            'hp' => 'HP',
            'acer' => 'Acer',
            'msi' => 'MSI',
            'intel' => 'Intel',
            'amd' => 'AMD',
            'nvidia' => 'NVIDIA',
        ];

        $result = [];
        foreach ($defs as $slug => $name) {
            $result[$slug] = Manufacturer::query()->firstOrCreate(
                ['slug' => $slug],
                ['name' => $name]
            );
        }

        return $result;
    }

    /**
     * @param  array<string, Manufacturer>  $mfrs
     * @return array<string, HardwareComponent>
     */
    private function seedMobileCpus(int $cpuTypeId, array $mfrs, ComponentScoringService $scoringService): array
    {
        $defs = [
            'intel-core-ultra-9-185h' => [
                'mfr' => 'intel', 'family' => 'Core Ultra 9', 'model' => '185H', 'year' => 2024,
                'cores' => 16, 'threads' => 22, 'base' => 2.3, 'boost' => 5.1, 'tdp' => 45,
                'single' => 7.6, 'multi' => 86.0, 'igpu' => true,
            ],
            'intel-core-i9-14900hx' => [
                'mfr' => 'intel', 'family' => 'Core i9', 'model' => '14900HX', 'year' => 2024,
                'cores' => 24, 'threads' => 32, 'base' => 2.2, 'boost' => 5.8, 'tdp' => 55,
                'single' => 8.8, 'multi' => 132.0, 'igpu' => true,
            ],
            'intel-core-i7-13700h' => [
                'mfr' => 'intel', 'family' => 'Core i7', 'model' => '13700H', 'year' => 2023,
                'cores' => 14, 'threads' => 20, 'base' => 2.4, 'boost' => 5.0, 'tdp' => 45,
                'single' => 7.4, 'multi' => 76.0, 'igpu' => true,
            ],
            'intel-core-i5-13500h' => [
                'mfr' => 'intel', 'family' => 'Core i5', 'model' => '13500H', 'year' => 2023,
                'cores' => 12, 'threads' => 16, 'base' => 2.6, 'boost' => 4.7, 'tdp' => 45,
                'single' => 6.9, 'multi' => 62.0, 'igpu' => true,
            ],
            'intel-core-ultra-7-155u' => [
                'mfr' => 'intel', 'family' => 'Core Ultra 7', 'model' => '155U', 'year' => 2024,
                'cores' => 12, 'threads' => 14, 'base' => 1.7, 'boost' => 4.8, 'tdp' => 15,
                'single' => 7.0, 'multi' => 48.0, 'igpu' => true,
            ],
            'amd-ryzen-9-7945hx' => [
                'mfr' => 'amd', 'family' => 'Ryzen 9', 'model' => '7945HX', 'year' => 2023,
                'cores' => 16, 'threads' => 32, 'base' => 2.5, 'boost' => 5.4, 'tdp' => 55,
                'single' => 8.2, 'multi' => 128.0, 'igpu' => true,
            ],
            'apple-m3-max' => [
                'mfr' => 'apple', 'family' => 'M3 Max', 'model' => '16-Core', 'year' => 2023,
                'cores' => 16, 'threads' => 16, 'base' => 3.0, 'boost' => 4.05, 'tdp' => 40,
                'single' => 9.2, 'multi' => 118.0, 'igpu' => true,
            ],
        ];

        $cpus = [];
        foreach ($defs as $slug => $d) {
            $mfr = $mfrs[$d['mfr']];
            $component = HardwareComponent::query()->updateOrCreate(
                ['slug' => $slug],
                [
                    'type_id' => $cpuTypeId,
                    'manufacturer_id' => $mfr->id,
                    'family' => $d['family'],
                    'model' => $d['model'],
                    'display_name' => "{$mfr->name} {$d['family']} {$d['model']}",
                    'segment' => 'mobile',
                    'release_year' => $d['year'],
                    'completeness_score' => 90,
                    'data_status' => 'verified',
                ]
            );

            CpuSpec::query()->updateOrCreate(
                ['component_id' => $component->id],
                [
                    'manufacturer_id' => $mfr->id,
                    'release_year' => $d['year'],
                    'socket' => 'BGA-Mobile',
                    'cores' => $d['cores'],
                    'threads' => $d['threads'],
                    'base_clock_mhz' => (int) ($d['base'] * 1000),
                    'boost_clock_mhz' => (int) ($d['boost'] * 1000),
                    'tdp_w' => $d['tdp'],
                    'has_igpu' => $d['igpu'],
                    'is_mobile' => true,
                ]
            );

            $component->load(['type', 'cpuSpec']);
            $scoringService->scoreComponent($component);
            $cpus[$slug] = $component;
        }

        return $cpus;
    }

    /**
     * @param  array<string, Manufacturer>  $mfrs
     * @return array<string, HardwareComponent>
     */
    private function seedMobileGpus(int $gpuTypeId, array $mfrs, ComponentScoringService $scoringService): array
    {
        $defs = [
            'rtx-4090-laptop' => [
                'mfr' => 'nvidia', 'family' => 'GeForce RTX', 'model' => '4090 Laptop', 'year' => 2023,
                'vram' => 16, 'tdp' => 150, 'r1080' => 95.0, 'r1440' => 86.0, 'r4k' => 58.0, 'comp' => 78.0, 'igpu' => false,
            ],
            'rtx-4080-laptop' => [
                'mfr' => 'nvidia', 'family' => 'GeForce RTX', 'model' => '4080 Laptop', 'year' => 2023,
                'vram' => 12, 'tdp' => 150, 'r1080' => 82.0, 'r1440' => 72.0, 'r4k' => 45.0, 'comp' => 65.0, 'igpu' => false,
            ],
            'rtx-4070-laptop' => [
                'mfr' => 'nvidia', 'family' => 'GeForce RTX', 'model' => '4070 Laptop', 'year' => 2023,
                'vram' => 8, 'tdp' => 115, 'r1080' => 64.0, 'r1440' => 50.0, 'r4k' => 29.0, 'comp' => 46.0, 'igpu' => false,
            ],
            'rtx-4060-laptop' => [
                'mfr' => 'nvidia', 'family' => 'GeForce RTX', 'model' => '4060 Laptop', 'year' => 2023,
                'vram' => 8, 'tdp' => 100, 'r1080' => 54.0, 'r1440' => 40.0, 'r4k' => 22.0, 'comp' => 38.0, 'igpu' => false,
            ],
            'rtx-4050-laptop' => [
                'mfr' => 'nvidia', 'family' => 'GeForce RTX', 'model' => '4050 Laptop', 'year' => 2023,
                'vram' => 6, 'tdp' => 75, 'r1080' => 42.0, 'r1440' => 30.0, 'r4k' => 16.0, 'comp' => 28.0, 'igpu' => false,
            ],
            'apple-m3-max-40c-gpu' => [
                'mfr' => 'apple', 'family' => 'M3 Max', 'model' => '40-Core GPU', 'year' => 2023,
                'vram' => 48, 'tdp' => 50, 'r1080' => 68.0, 'r1440' => 54.0, 'r4k' => 34.0, 'comp' => 72.0, 'igpu' => true,
            ],
        ];

        $gpus = [];
        foreach ($defs as $slug => $d) {
            $mfr = $mfrs[$d['mfr']];
            $component = HardwareComponent::query()->updateOrCreate(
                ['slug' => $slug],
                [
                    'type_id' => $gpuTypeId,
                    'manufacturer_id' => $mfr->id,
                    'family' => $d['family'],
                    'model' => $d['model'],
                    'display_name' => "{$mfr->name} {$d['family']} {$d['model']}",
                    'segment' => 'mobile',
                    'release_year' => $d['year'],
                    'completeness_score' => 90,
                    'data_status' => 'verified',
                ]
            );

            GpuSpec::query()->updateOrCreate(
                ['component_id' => $component->id],
                [
                    'manufacturer_id' => $mfr->id,
                    'release_year' => $d['year'],
                    'vram_gb' => $d['vram'],
                    'vram_type' => $d['mfr'] === 'apple' ? 'Unified' : 'GDDR6',
                    'shader_units' => (int) ($d['r1080'] * 100),
                    'memory_bandwidth_gbs' => $d['r1080'] * 5.0,
                    'boost_clock_mhz' => 2100,
                    'tdp_w' => $d['tdp'],
                    'is_mobile' => true,
                    'is_integrated' => $d['igpu'],
                ]
            );

            $component->load(['type', 'gpuSpec']);
            $scoringService->scoreComponent($component);
            $gpus[$slug] = $component;
        }

        return $gpus;
    }

    /**
     * @param  array<string, Manufacturer>  $mfrs
     * @param  array<string, HardwareComponent>  $cpus
     * @param  array<string, HardwareComponent>  $gpus
     */
    private function seedLaptops(int $laptopTypeId, array $mfrs, array $cpus, array $gpus): void
    {
        $laptops = [
            [
                'slug' => 'asus-rog-zephyrus-g16-2024',
                'mfr' => 'asus', 'family' => 'ROG Zephyrus', 'model' => 'G16 GU605', 'display_name' => 'ASUS ROG Zephyrus G16 (2024)',
                'year' => 2024, 'msrp' => 249900, 'series' => 'ROG Zephyrus', 'category' => 'gaming',
                'screen' => 16.0, 'res' => '2560x1600', 'hz' => 240, 'panel' => 'OLED', 'srgb' => 100,
                'weight' => 1.85, 'battery' => 90.0, 'charger' => 240, 'up_ram' => false, 'up_ssd' => true, 'cooling' => 4,
                'configs' => [
                    ['sku' => 'GU605-4070-16G', 'cpu' => 'intel-core-ultra-9-185h', 'gpu' => 'rtx-4070-laptop', 'ram' => 16, 'ram_type' => 'LPDDR5X', 'mts' => 7467, 'soldered' => true, 'ssd' => 1000, 'tgp' => 105],
                    ['sku' => 'GU605-4080-32G', 'cpu' => 'intel-core-ultra-9-185h', 'gpu' => 'rtx-4080-laptop', 'ram' => 32, 'ram_type' => 'LPDDR5X', 'mts' => 7467, 'soldered' => true, 'ssd' => 2000, 'tgp' => 115],
                ],
            ],
            [
                'slug' => 'lenovo-legion-pro-7i-gen9',
                'mfr' => 'lenovo', 'family' => 'Legion Pro', 'model' => '7i Gen 9', 'display_name' => 'Lenovo Legion Pro 7i Gen 9',
                'year' => 2024, 'msrp' => 269900, 'series' => 'Legion Pro', 'category' => 'gaming',
                'screen' => 16.0, 'res' => '2560x1600', 'hz' => 240, 'panel' => 'IPS', 'srgb' => 100,
                'weight' => 2.62, 'battery' => 99.9, 'charger' => 330, 'up_ram' => true, 'up_ssd' => true, 'cooling' => 5,
                'configs' => [
                    ['sku' => 'LEG7I-4080-32G', 'cpu' => 'intel-core-i9-14900hx', 'gpu' => 'rtx-4080-laptop', 'ram' => 32, 'ram_type' => 'DDR5', 'mts' => 5600, 'soldered' => false, 'ssd' => 1000, 'tgp' => 175],
                    ['sku' => 'LEG7I-4090-32G', 'cpu' => 'intel-core-i9-14900hx', 'gpu' => 'rtx-4090-laptop', 'ram' => 32, 'ram_type' => 'DDR5', 'mts' => 5600, 'soldered' => false, 'ssd' => 2000, 'tgp' => 175],
                ],
            ],
            [
                'slug' => 'apple-macbook-pro-16-m3-max',
                'mfr' => 'apple', 'family' => 'MacBook Pro', 'model' => '16 M3 Max', 'display_name' => 'Apple MacBook Pro 16" M3 Max',
                'year' => 2023, 'msrp' => 349900, 'series' => 'MacBook Pro', 'category' => 'creator',
                'screen' => 16.2, 'res' => '3456x2234', 'hz' => 120, 'panel' => 'Mini-LED', 'srgb' => 100,
                'weight' => 2.16, 'battery' => 100.0, 'charger' => 140, 'up_ram' => false, 'up_ssd' => false, 'cooling' => 4,
                'configs' => [
                    ['sku' => 'MBP16-M3MAX-48G', 'cpu' => 'apple-m3-max', 'gpu' => 'apple-m3-max-40c-gpu', 'ram' => 48, 'ram_type' => 'Unified', 'mts' => 6400, 'soldered' => true, 'ssd' => 1000, 'tgp' => 50],
                ],
            ],
            [
                'slug' => 'dell-xps-15-9530',
                'mfr' => 'dell', 'family' => 'XPS', 'model' => '15 9530', 'display_name' => 'Dell XPS 15 9530',
                'year' => 2023, 'msrp' => 199900, 'series' => 'XPS', 'category' => 'creator',
                'screen' => 15.6, 'res' => '3456x2160', 'hz' => 60, 'panel' => 'OLED', 'srgb' => 100,
                'weight' => 1.92, 'battery' => 86.0, 'charger' => 130, 'up_ram' => true, 'up_ssd' => true, 'cooling' => 3,
                'configs' => [
                    ['sku' => 'XPS15-4060-16G', 'cpu' => 'intel-core-i7-13700h', 'gpu' => 'rtx-4060-laptop', 'ram' => 16, 'ram_type' => 'DDR5', 'mts' => 4800, 'soldered' => false, 'ssd' => 1000, 'tgp' => 40],
                    ['sku' => 'XPS15-4070-32G', 'cpu' => 'intel-core-i7-13700h', 'gpu' => 'rtx-4070-laptop', 'ram' => 32, 'ram_type' => 'DDR5', 'mts' => 4800, 'soldered' => false, 'ssd' => 1000, 'tgp' => 40],
                ],
            ],
            [
                'slug' => 'hp-victus-16-r0000',
                'mfr' => 'hp', 'family' => 'Victus', 'model' => '16-r0000', 'display_name' => 'HP Victus 16 Gaming',
                'year' => 2023, 'msrp' => 109900, 'series' => 'Victus', 'category' => 'budget',
                'screen' => 16.1, 'res' => '1920x1080', 'hz' => 144, 'panel' => 'IPS', 'srgb' => 65,
                'weight' => 2.33, 'battery' => 70.0, 'charger' => 200, 'up_ram' => true, 'up_ssd' => true, 'cooling' => 3,
                'configs' => [
                    ['sku' => 'VICTUS16-4050-16G', 'cpu' => 'intel-core-i5-13500h', 'gpu' => 'rtx-4050-laptop', 'ram' => 16, 'ram_type' => 'DDR5', 'mts' => 5200, 'soldered' => false, 'ssd' => 512, 'tgp' => 75],
                    ['sku' => 'VICTUS16-4060-16G', 'cpu' => 'intel-core-i7-13700h', 'gpu' => 'rtx-4060-laptop', 'ram' => 16, 'ram_type' => 'DDR5', 'mts' => 5200, 'soldered' => false, 'ssd' => 1000, 'tgp' => 120],
                ],
            ],
            [
                'slug' => 'acer-predator-helios-neo-16',
                'mfr' => 'acer', 'family' => 'Predator Helios Neo', 'model' => 'PHN16-72', 'display_name' => 'Acer Predator Helios Neo 16',
                'year' => 2024, 'msrp' => 159900, 'series' => 'Predator', 'category' => 'gaming',
                'screen' => 16.0, 'res' => '2560x1600', 'hz' => 165, 'panel' => 'IPS', 'srgb' => 100,
                'weight' => 2.60, 'battery' => 90.0, 'charger' => 330, 'up_ram' => true, 'up_ssd' => true, 'cooling' => 4,
                'configs' => [
                    ['sku' => 'PHN16-4060-16G', 'cpu' => 'intel-core-i7-13700h', 'gpu' => 'rtx-4060-laptop', 'ram' => 16, 'ram_type' => 'DDR5', 'mts' => 5600, 'soldered' => false, 'ssd' => 1000, 'tgp' => 140],
                    ['sku' => 'PHN16-4070-32G', 'cpu' => 'intel-core-i9-14900hx', 'gpu' => 'rtx-4070-laptop', 'ram' => 32, 'ram_type' => 'DDR5', 'mts' => 5600, 'soldered' => false, 'ssd' => 1000, 'tgp' => 140],
                ],
            ],
            [
                'slug' => 'lenovo-thinkpad-x1-carbon-gen12',
                'mfr' => 'lenovo', 'family' => 'ThinkPad X1 Carbon', 'model' => 'Gen 12', 'display_name' => 'Lenovo ThinkPad X1 Carbon Gen 12',
                'year' => 2024, 'msrp' => 189900, 'series' => 'ThinkPad X1', 'category' => 'business',
                'screen' => 14.0, 'res' => '2880x1800', 'hz' => 120, 'panel' => 'OLED', 'srgb' => 100,
                'weight' => 1.09, 'battery' => 57.0, 'charger' => 65, 'up_ram' => false, 'up_ssd' => true, 'cooling' => 3,
                'configs' => [
                    ['sku' => 'X1C12-155U-16G', 'cpu' => 'intel-core-ultra-7-155u', 'gpu' => null, 'ram' => 16, 'ram_type' => 'LPDDR5X', 'mts' => 6400, 'soldered' => true, 'ssd' => 512, 'tgp' => null],
                    ['sku' => 'X1C12-185H-32G', 'cpu' => 'intel-core-ultra-9-185h', 'gpu' => null, 'ram' => 32, 'ram_type' => 'LPDDR5X', 'mts' => 6400, 'soldered' => true, 'ssd' => 1000, 'tgp' => null],
                ],
            ],
            [
                'slug' => 'asus-zenbook-14-oled-ux3405',
                'mfr' => 'asus', 'family' => 'Zenbook', 'model' => '14 OLED UX3405', 'display_name' => 'ASUS Zenbook 14 OLED (UX3405)',
                'year' => 2024, 'msrp' => 119900, 'series' => 'Zenbook', 'category' => 'ultrabook',
                'screen' => 14.0, 'res' => '2880x1800', 'hz' => 120, 'panel' => 'OLED', 'srgb' => 100,
                'weight' => 1.20, 'battery' => 75.0, 'charger' => 65, 'up_ram' => false, 'up_ssd' => true, 'cooling' => 3,
                'configs' => [
                    ['sku' => 'UX3405-155U-16G', 'cpu' => 'intel-core-ultra-7-155u', 'gpu' => null, 'ram' => 16, 'ram_type' => 'LPDDR5X', 'mts' => 7467, 'soldered' => true, 'ssd' => 1000, 'tgp' => null],
                ],
            ],
            [
                'slug' => 'msi-raider-ge78-hx-14v',
                'mfr' => 'msi', 'family' => 'Raider', 'model' => 'GE78 HX 14V', 'display_name' => 'MSI Raider GE78 HX 14V',
                'year' => 2024, 'msrp' => 329900, 'series' => 'Raider', 'category' => 'workstation',
                'screen' => 17.0, 'res' => '2560x1600', 'hz' => 240, 'panel' => 'IPS', 'srgb' => 100,
                'weight' => 3.10, 'battery' => 99.9, 'charger' => 330, 'up_ram' => true, 'up_ssd' => true, 'cooling' => 5,
                'configs' => [
                    ['sku' => 'GE78-4090-64G', 'cpu' => 'intel-core-i9-14900hx', 'gpu' => 'rtx-4090-laptop', 'ram' => 64, 'ram_type' => 'DDR5', 'mts' => 5600, 'soldered' => false, 'ssd' => 2000, 'tgp' => 175],
                ],
            ],
        ];

        foreach ($laptops as $l) {
            $mfr = $mfrs[$l['mfr']];
            $component = HardwareComponent::query()->updateOrCreate(
                ['slug' => $l['slug']],
                [
                    'type_id' => $laptopTypeId,
                    'manufacturer_id' => $mfr->id,
                    'family' => $l['family'],
                    'model' => $l['model'],
                    'display_name' => $l['display_name'],
                    'segment' => $l['category'] === 'workstation' ? 'workstation' : 'mobile',
                    'release_year' => $l['year'],
                    'msrp_usd_cents' => $l['msrp'],
                    'completeness_score' => 95,
                    'data_status' => 'verified',
                ]
            );

            LaptopModel::query()->updateOrCreate(
                ['component_id' => $component->id],
                [
                    'series' => $l['series'],
                    'category' => $l['category'],
                    'screen_size_in' => $l['screen'],
                    'resolution' => $l['res'],
                    'refresh_hz' => $l['hz'],
                    'panel_type' => $l['panel'],
                    'srgb_pct' => $l['srgb'],
                    'weight_kg' => $l['weight'],
                    'battery_wh' => $l['battery'],
                    'charger_w' => $l['charger'],
                    'ports_json' => ['USB-C', 'Thunderbolt 4', 'HDMI 2.1', 'USB-A'],
                    'upgradeable_ram' => $l['up_ram'],
                    'upgradeable_storage' => $l['up_ssd'],
                    'cooling_tier' => $l['cooling'],
                    'keyboard_layouts' => 'EN/AR',
                ]
            );

            foreach ($l['configs'] as $cfg) {
                LaptopConfiguration::query()->updateOrCreate(
                    [
                        'laptop_id' => $component->id,
                        'sku' => $cfg['sku'],
                    ],
                    [
                        'cpu_id' => $cpus[$cfg['cpu']]->id,
                        'gpu_id' => $cfg['gpu'] ? $gpus[$cfg['gpu']]->id : null,
                        'ram_gb' => $cfg['ram'],
                        'ram_type' => $cfg['ram_type'],
                        'ram_speed_mts' => $cfg['mts'],
                        'ram_soldered' => $cfg['soldered'],
                        'storage_gb' => $cfg['ssd'],
                        'storage_kind' => 'nvme',
                        'gpu_tgp_w' => $cfg['tgp'],
                        'region' => 'MENA',
                    ]
                );
            }
        }
    }

    private function seedSoftwareTitles(): void
    {
        $workloads = WorkloadProfile::query()->pluck('id', 'code');

        $titles = [
            [
                'name' => 'Cyberpunk 2077', 'kind' => 'game', 'vendor' => 'CD Projekt Red', 'year' => 2020, 'workload' => 'gaming_1440p',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => '1080p', 'fps' => 30, 'cpu_s' => 35, 'cpu_m' => 30, 'gpu' => 28, 'vram' => 6, 'ram' => 12, 'ssd' => 70, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => '1080p', 'fps' => 60, 'cpu_s' => 50, 'cpu_m' => 45, 'gpu' => 48, 'vram' => 8, 'ram' => 16, 'ssd' => 70, 'needs_ssd' => true],
                    ['tier' => 'high', 'res' => '1440p', 'fps' => 60, 'cpu_s' => 60, 'cpu_m' => 55, 'gpu' => 64, 'vram' => 10, 'ram' => 16, 'ssd' => 70, 'needs_ssd' => true],
                    ['tier' => 'ultra', 'res' => '4K', 'fps' => 60, 'cpu_s' => 70, 'cpu_m' => 65, 'gpu' => 82, 'vram' => 12, 'ram' => 32, 'ssd' => 70, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'Valorant', 'kind' => 'game', 'vendor' => 'Riot Games', 'year' => 2020, 'workload' => 'gaming_1080p',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => '1080p', 'fps' => 60, 'cpu_s' => 20, 'cpu_m' => 15, 'gpu' => 10, 'vram' => 1, 'ram' => 4, 'ssd' => 30, 'needs_ssd' => false],
                    ['tier' => 'recommended', 'res' => '1080p', 'fps' => 144, 'cpu_s' => 40, 'cpu_m' => 30, 'gpu' => 22, 'vram' => 4, 'ram' => 8, 'ssd' => 30, 'needs_ssd' => true],
                    ['tier' => 'high', 'res' => '1080p', 'fps' => 240, 'cpu_s' => 60, 'cpu_m' => 45, 'gpu' => 35, 'vram' => 4, 'ram' => 16, 'ssd' => 30, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'Counter-Strike 2', 'kind' => 'game', 'vendor' => 'Valve', 'year' => 2023, 'workload' => 'gaming_1080p',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => '1080p', 'fps' => 60, 'cpu_s' => 30, 'cpu_m' => 25, 'gpu' => 18, 'vram' => 2, 'ram' => 8, 'ssd' => 85, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => '1080p', 'fps' => 144, 'cpu_s' => 50, 'cpu_m' => 40, 'gpu' => 38, 'vram' => 6, 'ram' => 16, 'ssd' => 85, 'needs_ssd' => true],
                    ['tier' => 'high', 'res' => '1440p', 'fps' => 240, 'cpu_s' => 68, 'cpu_m' => 55, 'gpu' => 55, 'vram' => 8, 'ram' => 16, 'ssd' => 85, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'Elden Ring', 'kind' => 'game', 'vendor' => 'FromSoftware', 'year' => 2022, 'workload' => 'gaming_1080p',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => '1080p', 'fps' => 30, 'cpu_s' => 32, 'cpu_m' => 28, 'gpu' => 25, 'vram' => 3, 'ram' => 12, 'ssd' => 60, 'needs_ssd' => false],
                    ['tier' => 'recommended', 'res' => '1080p', 'fps' => 60, 'cpu_s' => 45, 'cpu_m' => 40, 'gpu' => 42, 'vram' => 8, 'ram' => 16, 'ssd' => 60, 'needs_ssd' => true],
                    ['tier' => 'ultra', 'res' => '4K', 'fps' => 60, 'cpu_s' => 60, 'cpu_m' => 50, 'gpu' => 68, 'vram' => 10, 'ram' => 16, 'ssd' => 60, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'Alan Wake 2', 'kind' => 'game', 'vendor' => 'Remedy Entertainment', 'year' => 2023, 'workload' => 'gaming_1440p',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => '1080p', 'fps' => 30, 'cpu_s' => 42, 'cpu_m' => 38, 'gpu' => 40, 'vram' => 6, 'ram' => 16, 'ssd' => 90, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => '1080p', 'fps' => 60, 'cpu_s' => 55, 'cpu_m' => 50, 'gpu' => 58, 'vram' => 8, 'ram' => 16, 'ssd' => 90, 'needs_ssd' => true],
                    ['tier' => 'ultra', 'res' => '4K', 'fps' => 60, 'cpu_s' => 70, 'cpu_m' => 65, 'gpu' => 86, 'vram' => 16, 'ram' => 32, 'ssd' => 90, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'Microsoft Flight Simulator', 'kind' => 'game', 'vendor' => 'Xbox Game Studios', 'year' => 2020, 'workload' => 'gaming_1440p',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => '1080p', 'fps' => 30, 'cpu_s' => 38, 'cpu_m' => 32, 'gpu' => 28, 'vram' => 4, 'ram' => 16, 'ssd' => 150, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => '1440p', 'fps' => 60, 'cpu_s' => 62, 'cpu_m' => 55, 'gpu' => 55, 'vram' => 8, 'ram' => 32, 'ssd' => 150, 'needs_ssd' => true],
                    ['tier' => 'ultra', 'res' => '4K', 'fps' => 60, 'cpu_s' => 75, 'cpu_m' => 70, 'gpu' => 80, 'vram' => 12, 'ram' => 32, 'ssd' => 150, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => "Baldur's Gate 3", 'kind' => 'game', 'vendor' => 'Larian Studios', 'year' => 2023, 'workload' => 'gaming_1080p',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => '1080p', 'fps' => 30, 'cpu_s' => 32, 'cpu_m' => 28, 'gpu' => 24, 'vram' => 4, 'ram' => 8, 'ssd' => 150, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => '1440p', 'fps' => 60, 'cpu_s' => 52, 'cpu_m' => 48, 'gpu' => 48, 'vram' => 8, 'ram' => 16, 'ssd' => 150, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'Adobe Premiere Pro', 'kind' => 'creative', 'vendor' => 'Adobe', 'year' => 2024, 'workload' => 'video_editing',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => '1080p', 'fps' => null, 'cpu_s' => 40, 'cpu_m' => 42, 'gpu' => 22, 'vram' => 4, 'ram' => 16, 'ssd' => 50, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => '4K', 'fps' => null, 'cpu_s' => 62, 'cpu_m' => 68, 'gpu' => 48, 'vram' => 8, 'ram' => 32, 'ssd' => 100, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'DaVinci Resolve Studio', 'kind' => 'creative', 'vendor' => 'Blackmagic Design', 'year' => 2024, 'workload' => 'video_editing',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => '1080p', 'fps' => null, 'cpu_s' => 42, 'cpu_m' => 45, 'gpu' => 30, 'vram' => 4, 'ram' => 16, 'ssd' => 50, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => '4K', 'fps' => null, 'cpu_s' => 62, 'cpu_m' => 70, 'gpu' => 58, 'vram' => 8, 'ram' => 32, 'ssd' => 100, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'Blender', 'kind' => 'creative', 'vendor' => 'Blender Foundation', 'year' => 2024, 'workload' => '3d_rendering',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => null, 'fps' => null, 'cpu_s' => 35, 'cpu_m' => 38, 'gpu' => 25, 'vram' => 4, 'ram' => 16, 'ssd' => 20, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => null, 'fps' => null, 'cpu_s' => 60, 'cpu_m' => 72, 'gpu' => 60, 'vram' => 8, 'ram' => 32, 'ssd' => 50, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'Adobe Photoshop', 'kind' => 'creative', 'vendor' => 'Adobe', 'year' => 2024, 'workload' => 'photo_editing',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => null, 'fps' => null, 'cpu_s' => 35, 'cpu_m' => 25, 'gpu' => 15, 'vram' => 2, 'ram' => 8, 'ssd' => 20, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => null, 'fps' => null, 'cpu_s' => 58, 'cpu_m' => 45, 'gpu' => 35, 'vram' => 6, 'ram' => 16, 'ssd' => 50, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'Autodesk AutoCAD', 'kind' => 'cad', 'vendor' => 'Autodesk', 'year' => 2024, 'workload' => 'cad_engineering',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => null, 'fps' => null, 'cpu_s' => 42, 'cpu_m' => 30, 'gpu' => 18, 'vram' => 2, 'ram' => 8, 'ssd' => 20, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => null, 'fps' => null, 'cpu_s' => 65, 'cpu_m' => 50, 'gpu' => 42, 'vram' => 8, 'ram' => 16, 'ssd' => 50, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'SolidWorks', 'kind' => 'cad', 'vendor' => 'Dassault Systèmes', 'year' => 2024, 'workload' => 'cad_engineering',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => null, 'fps' => null, 'cpu_s' => 48, 'cpu_m' => 40, 'gpu' => 30, 'vram' => 4, 'ram' => 16, 'ssd' => 30, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => null, 'fps' => null, 'cpu_s' => 68, 'cpu_m' => 60, 'gpu' => 55, 'vram' => 8, 'ram' => 32, 'ssd' => 60, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'Android Studio', 'kind' => 'dev', 'vendor' => 'Google', 'year' => 2024, 'workload' => 'software_dev',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => null, 'fps' => null, 'cpu_s' => 38, 'cpu_m' => 38, 'gpu' => 10, 'vram' => 0, 'ram' => 8, 'ssd' => 30, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => null, 'fps' => null, 'cpu_s' => 58, 'cpu_m' => 60, 'gpu' => 15, 'vram' => 0, 'ram' => 16, 'ssd' => 60, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'Docker Desktop & VS Code', 'kind' => 'dev', 'vendor' => 'Docker / Microsoft', 'year' => 2024, 'workload' => 'software_dev',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => null, 'fps' => null, 'cpu_s' => 30, 'cpu_m' => 32, 'gpu' => 0, 'vram' => 0, 'ram' => 8, 'ssd' => 20, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => null, 'fps' => null, 'cpu_s' => 52, 'cpu_m' => 58, 'gpu' => 0, 'vram' => 0, 'ram' => 32, 'ssd' => 60, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'PyTorch', 'kind' => 'ai', 'vendor' => 'Linux Foundation / Meta', 'year' => 2024, 'workload' => 'ai_ml',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => null, 'fps' => null, 'cpu_s' => 40, 'cpu_m' => 45, 'gpu' => 35, 'vram' => 6, 'ram' => 16, 'ssd' => 40, 'needs_ssd' => true],
                    ['tier' => 'recommended', 'res' => null, 'fps' => null, 'cpu_s' => 60, 'cpu_m' => 68, 'gpu' => 68, 'vram' => 12, 'ram' => 32, 'ssd' => 100, 'needs_ssd' => true],
                ],
            ],
            [
                'name' => 'Microsoft Office 365', 'kind' => 'office', 'vendor' => 'Microsoft', 'year' => 2024, 'workload' => 'office_productivity',
                'reqs' => [
                    ['tier' => 'minimum', 'res' => null, 'fps' => null, 'cpu_s' => 15, 'cpu_m' => 15, 'gpu' => 0, 'vram' => 0, 'ram' => 4, 'ssd' => 10, 'needs_ssd' => false],
                    ['tier' => 'recommended', 'res' => null, 'fps' => null, 'cpu_s' => 30, 'cpu_m' => 25, 'gpu' => 0, 'vram' => 0, 'ram' => 8, 'ssd' => 20, 'needs_ssd' => true],
                ],
            ],
        ];

        foreach ($titles as $t) {
            $title = SoftwareTitle::query()->updateOrCreate(
                ['name' => $t['name']],
                [
                    'kind' => $t['kind'],
                    'vendor' => $t['vendor'],
                    'release_year' => $t['year'],
                    'workload_id' => $workloads->get($t['workload']),
                ]
            );

            foreach ($t['reqs'] as $r) {
                SoftwareRequirement::query()->updateOrCreate(
                    [
                        'software_id' => $title->id,
                        'tier' => $r['tier'],
                    ],
                    [
                        'target_resolution' => $r['res'],
                        'target_fps' => $r['fps'],
                        'min_cpu_single' => $r['cpu_s'],
                        'min_cpu_multi' => $r['cpu_m'],
                        'min_gpu_score' => $r['gpu'],
                        'min_vram_gb' => $r['vram'],
                        'min_ram_gb' => $r['ram'],
                        'storage_gb' => $r['ssd'],
                        'needs_ssd' => $r['needs_ssd'],
                    ]
                );
            }
        }
    }
}

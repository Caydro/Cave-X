<?php

namespace App\Modules\HardwareCatalog\Import;

use InvalidArgumentException;
use Symfony\Component\HttpFoundation\StreamedResponse;

class CsvTemplateService
{
    public const T1_TYPES = [
        'cpu',
        'gpu',
        'motherboard',
        'ram',
        'storage',
        'psu',
        'case',
        'cooler',
        'monitor',
    ];

    private const BASE_HEADERS = [
        'manufacturer',
        'model',
        'display_name',
        'family',
        'codename',
        'architecture',
        'segment',
        'release_date',
        'release_year',
        'msrp_usd_cents',
        'data_status',
        'aliases',
    ];

    /**
     * @var array<string, string[]>
     */
    private const TYPE_SPEC_HEADERS = [
        'cpu' => [
            'socket',
            'cores',
            'performance_cores',
            'efficiency_cores',
            'threads',
            'base_clock_mhz',
            'boost_clock_mhz',
            'l3_cache_mb',
            'tdp_w',
            'max_turbo_power_w',
            'process_nm',
            'memory_types',
            'max_memory_gb',
            'max_memory_speed_mts',
            'pcie_version',
            'pcie_lanes',
            'has_igpu',
            'igpu_name',
            'is_mobile',
            'unlocked',
            'includes_cooler',
        ],
        'gpu' => [
            'vram_gb',
            'vram_type',
            'memory_bus_bit',
            'memory_bandwidth_gbs',
            'shader_units',
            'rt_cores',
            'tensor_cores',
            'base_clock_mhz',
            'boost_clock_mhz',
            'tdp_w',
            'recommended_psu_w',
            'pcie_version',
            'pcie_lanes',
            'power_connectors',
            'length_mm',
            'slot_width',
            'is_mobile',
            'is_integrated',
            'video_encoders',
            'max_displays',
        ],
        'motherboard' => [
            'socket',
            'chipset',
            'form_factor',
            'memory_type',
            'memory_slots',
            'max_memory_gb',
            'max_memory_speed',
            'm2_slots',
            'sata_ports',
            'pcie_x16_version',
            'pcie_x16_slots',
            'wifi',
            'vrm_quality_tier',
        ],
        'ram' => [
            'type',
            'capacity_gb',
            'modules',
            'speed_mts',
            'cas_latency',
            'voltage',
            'form_factor',
            'ecc',
            'height_mm',
        ],
        'storage' => [
            'kind',
            'interface',
            'form_factor',
            'capacity_gb',
            'seq_read_mbs',
            'seq_write_mbs',
            'rand_read_iops',
            'rand_write_iops',
            'endurance_tbw',
            'dram_cache',
            'pcie_version',
        ],
        'psu' => [
            'wattage',
            'efficiency_rating',
            'modular',
            'form_factor',
            'pcie_connectors',
            'eps_connectors',
            'atx_version',
        ],
        'case' => [
            'form_factors_supported',
            'max_gpu_length_mm',
            'max_cooler_height_mm',
            'radiator_support',
            'drive_bays',
            'fans_included',
        ],
        'cooler' => [
            'kind',
            'socket_support',
            'height_mm',
            'radiator_size_mm',
            'tdp_rating_w',
            'fan_size_mm',
        ],
        'monitor' => [
            'resolution',
            'refresh_hz',
            'panel_type',
            'size_in',
            'hdr',
            'color_gamut_srgb_pct',
            'response_ms',
        ],
    ];

    /**
     * @return string[]
     */
    public function supportedTypes(): array
    {
        return self::T1_TYPES;
    }

    /**
     * @return string[]
     */
    public function headersFor(string $typeCode): array
    {
        $this->assertSupportedType($typeCode);

        return array_merge(self::BASE_HEADERS, self::TYPE_SPEC_HEADERS[$typeCode]);
    }

    /**
     * @return array<string, scalar|null>
     */
    public function exampleRowFor(string $typeCode): array
    {
        $this->assertSupportedType($typeCode);

        $examples = [
            'cpu' => [
                'manufacturer' => 'AMD',
                'model' => 'Ryzen 7 7800X3D',
                'display_name' => 'AMD Ryzen 7 7800X3D',
                'family' => 'Ryzen 7',
                'codename' => 'Raphael',
                'architecture' => 'Zen 4',
                'segment' => 'enthusiast',
                'release_date' => '2023-04-06',
                'release_year' => 2023,
                'msrp_usd_cents' => 44900,
                'data_status' => 'verified',
                'aliases' => '7800X3D|100-100000910WOF',
                'socket' => 'AM5',
                'cores' => 8,
                'performance_cores' => 8,
                'efficiency_cores' => 0,
                'threads' => 16,
                'base_clock_mhz' => 4200,
                'boost_clock_mhz' => 5000,
                'l3_cache_mb' => 96,
                'tdp_w' => 120,
                'max_turbo_power_w' => 162,
                'process_nm' => 5,
                'memory_types' => 'DDR5',
                'max_memory_gb' => 128,
                'max_memory_speed_mts' => 5200,
                'pcie_version' => 5.0,
                'pcie_lanes' => 28,
                'has_igpu' => 'true',
                'igpu_name' => 'AMD Radeon Graphics',
                'is_mobile' => 'false',
                'unlocked' => 'false',
                'includes_cooler' => 'false',
            ],
            'gpu' => [
                'manufacturer' => 'NVIDIA',
                'model' => 'GeForce RTX 4070',
                'display_name' => 'NVIDIA GeForce RTX 4070',
                'family' => 'GeForce RTX 40',
                'codename' => 'AD104',
                'architecture' => 'Ada Lovelace',
                'segment' => 'performance',
                'release_date' => '2023-04-13',
                'release_year' => 2023,
                'msrp_usd_cents' => 59900,
                'data_status' => 'verified',
                'aliases' => 'RTX 4070|RTX4070',
                'vram_gb' => 12,
                'vram_type' => 'GDDR6X',
                'memory_bus_bit' => 192,
                'memory_bandwidth_gbs' => 504.2,
                'shader_units' => 5888,
                'rt_cores' => 46,
                'tensor_cores' => 184,
                'base_clock_mhz' => 1920,
                'boost_clock_mhz' => 2475,
                'tdp_w' => 200,
                'recommended_psu_w' => 650,
                'pcie_version' => 4.0,
                'pcie_lanes' => 16,
                'power_connectors' => '1x 16-pin',
                'length_mm' => 244,
                'slot_width' => 2.0,
                'is_mobile' => 'false',
                'is_integrated' => 'false',
                'video_encoders' => 'NVENC 8th Gen',
                'max_displays' => 4,
            ],
            'motherboard' => [
                'manufacturer' => 'ASUS',
                'model' => 'ROG STRIX B650E-F GAMING WIFI',
                'display_name' => 'ASUS ROG STRIX B650E-F GAMING WIFI',
                'family' => 'ROG STRIX',
                'codename' => null,
                'architecture' => null,
                'segment' => 'performance',
                'release_date' => '2022-10-10',
                'release_year' => 2022,
                'msrp_usd_cents' => 29999,
                'data_status' => 'verified',
                'aliases' => 'ROG STRIX B650E-F|B650E-F GAMING WIFI',
                'socket' => 'AM5',
                'chipset' => 'B650E',
                'form_factor' => 'ATX',
                'memory_type' => 'DDR5',
                'memory_slots' => 4,
                'max_memory_gb' => 192,
                'max_memory_speed' => 6400,
                'm2_slots' => 3,
                'sata_ports' => 4,
                'pcie_x16_version' => 5.0,
                'pcie_x16_slots' => 2,
                'wifi' => 'Wi-Fi 6E',
                'vrm_quality_tier' => 4,
            ],
            'ram' => [
                'manufacturer' => 'Corsair',
                'model' => 'CMK32GX5M2B6000C30',
                'display_name' => 'Corsair Vengeance 32GB (2x16GB) DDR5-6000 CL30',
                'family' => 'Vengeance',
                'codename' => null,
                'architecture' => null,
                'segment' => 'performance',
                'release_date' => '2022-09-01',
                'release_year' => 2022,
                'msrp_usd_cents' => 11499,
                'data_status' => 'verified',
                'aliases' => 'Vengeance 32GB DDR5-6000',
                'type' => 'DDR5',
                'capacity_gb' => 32,
                'modules' => 2,
                'speed_mts' => 6000,
                'cas_latency' => 30,
                'voltage' => 1.40,
                'form_factor' => 'DIMM',
                'ecc' => 'false',
                'height_mm' => 35,
            ],
            'storage' => [
                'manufacturer' => 'Samsung',
                'model' => 'MZ-V9P2T0B/AM',
                'display_name' => 'Samsung 990 PRO 2TB NVMe SSD',
                'family' => '990 PRO',
                'codename' => 'Pascal',
                'architecture' => 'V-NAND 3-bit MLC',
                'segment' => 'enthusiast',
                'release_date' => '2022-11-01',
                'release_year' => 2022,
                'msrp_usd_cents' => 17999,
                'data_status' => 'verified',
                'aliases' => '990 PRO 2TB|MZ-V9P2T0BW',
                'kind' => 'nvme',
                'interface' => 'PCIe 4.0 x4',
                'form_factor' => 'M.2 2280',
                'capacity_gb' => 2000,
                'seq_read_mbs' => 7450,
                'seq_write_mbs' => 6900,
                'rand_read_iops' => 1400000,
                'rand_write_iops' => 1550000,
                'endurance_tbw' => 1200,
                'dram_cache' => 'true',
                'pcie_version' => 4.0,
            ],
            'psu' => [
                'manufacturer' => 'Seasonic',
                'model' => 'FOCUS-GX-850-V3',
                'display_name' => 'Seasonic FOCUS GX-850 ATX 3.0',
                'family' => 'FOCUS GX',
                'codename' => null,
                'architecture' => null,
                'segment' => 'performance',
                'release_date' => '2023-06-01',
                'release_year' => 2023,
                'msrp_usd_cents' => 15999,
                'data_status' => 'verified',
                'aliases' => 'FOCUS GX-850',
                'wattage' => 850,
                'efficiency_rating' => '80+ Gold',
                'modular' => 'Full',
                'form_factor' => 'ATX',
                'pcie_connectors' => 3,
                'eps_connectors' => 2,
                'atx_version' => '3.0',
            ],
            'case' => [
                'manufacturer' => 'NZXT',
                'model' => 'CM-H71FB-01',
                'display_name' => 'NZXT H7 Flow',
                'family' => 'H7',
                'codename' => null,
                'architecture' => null,
                'segment' => 'mainstream',
                'release_date' => '2022-05-24',
                'release_year' => 2022,
                'msrp_usd_cents' => 12999,
                'data_status' => 'verified',
                'aliases' => 'H7 Flow',
                'form_factors_supported' => 'ATX,Micro-ATX,Mini-ITX,E-ATX',
                'max_gpu_length_mm' => 400,
                'max_cooler_height_mm' => 185,
                'radiator_support' => '360mm front, 360mm top',
                'drive_bays' => '2x 3.5", 4+2x 2.5"',
                'fans_included' => 2,
            ],
            'cooler' => [
                'manufacturer' => 'Noctua',
                'model' => 'NH-D15',
                'display_name' => 'Noctua NH-D15',
                'family' => 'NH-D',
                'codename' => null,
                'architecture' => null,
                'segment' => 'enthusiast',
                'release_date' => '2014-04-15',
                'release_year' => 2014,
                'msrp_usd_cents' => 10995,
                'data_status' => 'verified',
                'aliases' => 'NH-D15',
                'kind' => 'air',
                'socket_support' => 'AM4,AM5,LGA1700,LGA1851,LGA1200',
                'height_mm' => 165,
                'radiator_size_mm' => null,
                'tdp_rating_w' => 220,
                'fan_size_mm' => 140,
            ],
            'monitor' => [
                'manufacturer' => 'ASUS',
                'model' => 'PG27AQDM',
                'display_name' => 'ASUS ROG Swift OLED PG27AQDM',
                'family' => 'ROG Swift',
                'codename' => null,
                'architecture' => null,
                'segment' => 'enthusiast',
                'release_date' => '2023-03-01',
                'release_year' => 2023,
                'msrp_usd_cents' => 99900,
                'data_status' => 'verified',
                'aliases' => 'ROG Swift PG27AQDM',
                'resolution' => '2560x1440',
                'refresh_hz' => 240,
                'panel_type' => 'OLED',
                'size_in' => 26.5,
                'hdr' => 'HDR10',
                'color_gamut_srgb_pct' => 135,
                'response_ms' => 0.03,
            ],
        ];

        $headers = $this->headersFor($typeCode);
        $example = $examples[$typeCode];

        $ordered = [];
        foreach ($headers as $header) {
            $ordered[$header] = $example[$header] ?? null;
        }

        return $ordered;
    }

    public function generateCsv(string $typeCode): string
    {
        $headers = $this->headersFor($typeCode);
        $example = $this->exampleRowFor($typeCode);

        $handle = fopen('php://temp', 'r+');
        fputcsv($handle, $headers);
        fputcsv($handle, array_map(static fn ($v) => $v === null ? '' : (string) $v, array_values($example)));
        rewind($handle);
        $csv = stream_get_contents($handle);
        fclose($handle);

        return $csv === false ? '' : $csv;
    }

    public function downloadResponse(string $typeCode): StreamedResponse
    {
        $this->assertSupportedType($typeCode);
        $csv = $this->generateCsv($typeCode);

        return response()->streamDownload(
            static function () use ($csv): void {
                echo $csv;
            },
            "hardware_template_{$typeCode}.csv",
            [
                'Content-Type' => 'text/csv; charset=UTF-8',
            ]
        );
    }

    private function assertSupportedType(string $typeCode): void
    {
        if (! in_array($typeCode, self::T1_TYPES, true)) {
            throw new InvalidArgumentException("Unsupported T1 component type [{$typeCode}].");
        }
    }
}

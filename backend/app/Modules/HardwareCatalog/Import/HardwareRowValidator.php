<?php

namespace App\Modules\HardwareCatalog\Import;

use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;

class HardwareRowValidator
{
    private const SEGMENTS = [
        'budget',
        'mainstream',
        'performance',
        'enthusiast',
        'workstation',
        'server',
        'mobile',
        'embedded',
    ];

    private const DATA_STATUSES = [
        'draft',
        'verified',
        'needs_review',
        'deprecated',
    ];

    private const CPU_MEMORY_TYPES = [
        'DDR3',
        'DDR4',
        'DDR5',
        'LPDDR4',
        'LPDDR4X',
        'LPDDR5',
        'LPDDR5X',
    ];

    public function __construct(
        private readonly UnitNormalizer $normalizer,
    ) {}

    /**
     * Normalize and validate a single CSV row for the given T1 component type.
     *
     * @param  array<string, mixed>  $rawRow
     * @return array{valid: bool, data: array<string, mixed>, errors: string[]}
     */
    public function validate(string $typeCode, array $rawRow): array
    {
        if (! in_array($typeCode, CsvTemplateService::T1_TYPES, true)) {
            return [
                'valid' => false,
                'data' => [],
                'errors' => ["Unsupported T1 component type [{$typeCode}]."],
            ];
        }

        $data = $this->normalizer->normalize($typeCode, $rawRow);

        $rules = array_merge(
            $this->baseRules(),
            $this->typeRules($typeCode)
        );

        $validator = Validator::make($data, $rules);
        $errors = $validator->errors()->all();

        if ($typeCode === 'cpu' && isset($data['memory_types']) && $data['memory_types'] !== null) {
            $parts = array_filter(array_map('trim', explode(',', (string) $data['memory_types'])));
            $invalid = array_diff($parts, self::CPU_MEMORY_TYPES);
            if ($invalid !== []) {
                $errors[] = 'The memory_types field contains unsupported values: '.implode(', ', $invalid).'.';
            }
        }

        if ($errors !== []) {
            return [
                'valid' => false,
                'data' => $data,
                'errors' => array_values(array_unique($errors)),
            ];
        }

        return [
            'valid' => true,
            'data' => $data,
            'errors' => [],
        ];
    }

    /**
     * @return array<string, mixed>
     */
    private function baseRules(): array
    {
        return [
            'manufacturer' => ['required', 'string', 'max:120'],
            'model' => ['required', 'string', 'max:160'],
            'display_name' => ['nullable', 'string', 'max:255'],
            'family' => ['nullable', 'string', 'max:120'],
            'codename' => ['nullable', 'string', 'max:120'],
            'architecture' => ['nullable', 'string', 'max:120'],
            'segment' => ['nullable', Rule::in(self::SEGMENTS)],
            'release_date' => ['nullable', 'date_format:Y-m-d'],
            'release_year' => ['nullable', 'integer', 'min:1970', 'max:2100'],
            'msrp_usd_cents' => ['nullable', 'integer', 'min:0'],
            'data_status' => ['nullable', Rule::in(self::DATA_STATUSES)],
            'aliases' => ['nullable', 'string'],
        ];
    }

    /**
     * @return array<string, mixed>
     */
    private function typeRules(string $typeCode): array
    {
        return match ($typeCode) {
            'cpu' => [
                'socket' => ['nullable', 'string', 'max:40'],
                'cores' => ['nullable', 'integer', 'min:1', 'max:512'],
                'performance_cores' => ['nullable', 'integer', 'min:0', 'max:512'],
                'efficiency_cores' => ['nullable', 'integer', 'min:0', 'max:512'],
                'threads' => ['nullable', 'integer', 'min:1', 'max:1024'],
                'base_clock_mhz' => ['nullable', 'integer', 'min:100', 'max:20000'],
                'boost_clock_mhz' => ['nullable', 'integer', 'min:100', 'max:20000'],
                'l3_cache_mb' => ['nullable', 'numeric', 'min:0'],
                'tdp_w' => ['nullable', 'integer', 'min:1', 'max:2000'],
                'max_turbo_power_w' => ['nullable', 'integer', 'min:1', 'max:2000'],
                'process_nm' => ['nullable', 'integer', 'min:1', 'max:1000'],
                'memory_types' => ['nullable', 'string', 'max:100'],
                'max_memory_gb' => ['nullable', 'integer', 'min:1'],
                'max_memory_speed_mts' => ['nullable', 'integer', 'min:100'],
                'pcie_version' => ['nullable', 'numeric', 'min:1', 'max:9.9'],
                'pcie_lanes' => ['nullable', 'integer', 'min:1', 'max:256'],
                'has_igpu' => ['nullable', 'boolean'],
                'igpu_name' => ['nullable', 'string', 'max:120'],
                'is_mobile' => ['nullable', 'boolean'],
                'unlocked' => ['nullable', 'boolean'],
                'includes_cooler' => ['nullable', 'boolean'],
            ],
            'gpu' => [
                'vram_gb' => ['nullable', 'numeric', 'min:0'],
                'vram_type' => ['nullable', 'string', 'max:20'],
                'memory_bus_bit' => ['nullable', 'integer', 'min:16', 'max:8192'],
                'memory_bandwidth_gbs' => ['nullable', 'numeric', 'min:0'],
                'shader_units' => ['nullable', 'integer', 'min:1'],
                'rt_cores' => ['nullable', 'integer', 'min:0'],
                'tensor_cores' => ['nullable', 'integer', 'min:0'],
                'base_clock_mhz' => ['nullable', 'integer', 'min:50', 'max:10000'],
                'boost_clock_mhz' => ['nullable', 'integer', 'min:50', 'max:10000'],
                'tdp_w' => ['nullable', 'integer', 'min:1', 'max:2000'],
                'recommended_psu_w' => ['nullable', 'integer', 'min:100', 'max:3000'],
                'pcie_version' => ['nullable', 'numeric', 'min:1', 'max:9.9'],
                'pcie_lanes' => ['nullable', 'integer', 'min:1', 'max:32'],
                'power_connectors' => ['nullable', 'string', 'max:80'],
                'length_mm' => ['nullable', 'integer', 'min:50', 'max:600'],
                'slot_width' => ['nullable', 'numeric', 'min:0.5', 'max:8'],
                'is_mobile' => ['nullable', 'boolean'],
                'is_integrated' => ['nullable', 'boolean'],
                'video_encoders' => ['nullable', 'string', 'max:120'],
                'max_displays' => ['nullable', 'integer', 'min:1', 'max:16'],
            ],
            'motherboard' => [
                'socket' => ['nullable', 'string', 'max:40'],
                'chipset' => ['nullable', 'string', 'max:60'],
                'form_factor' => ['nullable', 'string', 'max:30'],
                'memory_type' => ['nullable', 'string', 'max:20'],
                'memory_slots' => ['nullable', 'integer', 'min:1', 'max:32'],
                'max_memory_gb' => ['nullable', 'integer', 'min:1'],
                'max_memory_speed' => ['nullable', 'integer', 'min:100'],
                'm2_slots' => ['nullable', 'integer', 'min:0', 'max:32'],
                'sata_ports' => ['nullable', 'integer', 'min:0', 'max:64'],
                'pcie_x16_version' => ['nullable', 'numeric', 'min:1', 'max:9.9'],
                'pcie_x16_slots' => ['nullable', 'integer', 'min:0', 'max:16'],
                'wifi' => ['nullable', 'string', 'max:40'],
                'vrm_quality_tier' => ['nullable', 'integer', 'min:1', 'max:5'],
            ],
            'ram' => [
                'type' => ['nullable', 'string', 'max:20'],
                'capacity_gb' => ['nullable', 'integer', 'min:1'],
                'modules' => ['nullable', 'integer', 'min:1', 'max:16'],
                'speed_mts' => ['nullable', 'integer', 'min:100'],
                'cas_latency' => ['nullable', 'integer', 'min:1', 'max:100'],
                'voltage' => ['nullable', 'numeric', 'min:0.5', 'max:3.0'],
                'form_factor' => ['nullable', Rule::in(['DIMM', 'SODIMM'])],
                'ecc' => ['nullable', 'boolean'],
                'height_mm' => ['nullable', 'integer', 'min:10', 'max:150'],
            ],
            'storage' => [
                'kind' => ['nullable', Rule::in(['nvme', 'sata_ssd', 'hdd'])],
                'interface' => ['nullable', 'string', 'max:40'],
                'form_factor' => ['nullable', 'string', 'max:30'],
                'capacity_gb' => ['nullable', 'integer', 'min:1'],
                'seq_read_mbs' => ['nullable', 'integer', 'min:1'],
                'seq_write_mbs' => ['nullable', 'integer', 'min:1'],
                'rand_read_iops' => ['nullable', 'integer', 'min:1'],
                'rand_write_iops' => ['nullable', 'integer', 'min:1'],
                'endurance_tbw' => ['nullable', 'integer', 'min:1'],
                'dram_cache' => ['nullable', 'boolean'],
                'pcie_version' => ['nullable', 'numeric', 'min:1', 'max:9.9'],
            ],
            'psu' => [
                'wattage' => ['nullable', 'integer', 'min:50', 'max:3000'],
                'efficiency_rating' => ['nullable', 'string', 'max:30'],
                'modular' => ['nullable', 'string', 'max:20'],
                'form_factor' => ['nullable', 'string', 'max:30'],
                'pcie_connectors' => ['nullable', 'integer', 'min:0', 'max:32'],
                'eps_connectors' => ['nullable', 'integer', 'min:0', 'max:16'],
                'atx_version' => ['nullable', 'string', 'max:20'],
            ],
            'case' => [
                'form_factors_supported' => ['nullable', 'string', 'max:120'],
                'max_gpu_length_mm' => ['nullable', 'integer', 'min:50', 'max:1000'],
                'max_cooler_height_mm' => ['nullable', 'integer', 'min:20', 'max:500'],
                'radiator_support' => ['nullable', 'string', 'max:120'],
                'drive_bays' => ['nullable', 'string', 'max:80'],
                'fans_included' => ['nullable', 'integer', 'min:0', 'max:32'],
            ],
            'cooler' => [
                'kind' => ['nullable', Rule::in(['air', 'aio'])],
                'socket_support' => ['nullable', 'string', 'max:200'],
                'height_mm' => ['nullable', 'integer', 'min:15', 'max:400'],
                'radiator_size_mm' => ['nullable', 'integer', 'min:80', 'max:600'],
                'tdp_rating_w' => ['nullable', 'integer', 'min:10', 'max:1000'],
                'fan_size_mm' => ['nullable', 'integer', 'min:40', 'max:300'],
            ],
            'monitor' => [
                'resolution' => ['nullable', 'string', 'max:30'],
                'refresh_hz' => ['nullable', 'integer', 'min:24', 'max:1000'],
                'panel_type' => ['nullable', 'string', 'max:30'],
                'size_in' => ['nullable', 'numeric', 'min:5', 'max:120'],
                'hdr' => ['nullable', 'string', 'max:40'],
                'color_gamut_srgb_pct' => ['nullable', 'integer', 'min:1', 'max:200'],
                'response_ms' => ['nullable', 'numeric', 'min:0.01', 'max:50'],
            ],
            default => [],
        };
    }
}

<?php

namespace Database\Seeders;

use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\DataSource;
use App\Modules\HardwareCatalog\Models\Manufacturer;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class SyntheticHardwareSeeder extends Seeder
{
    public const CHUNK_SIZE = 1000;

    public const DEFAULT_COUNT = 100000;

    private const SEGMENTS = [
        'budget',
        'mainstream',
        'performance',
        'enthusiast',
        'workstation',
    ];

    private const CPU_SOCKETS = ['AM4', 'AM5', 'LGA1700', 'LGA1851'];

    private const CPU_ARCHITECTURES = ['Zen 3', 'Zen 4', 'Zen 5', 'Alder Lake', 'Raptor Lake', 'Arrow Lake'];

    private const GPU_ARCHITECTURES = ['Ampere', 'Ada Lovelace', 'Blackwell', 'RDNA 2', 'RDNA 3', 'RDNA 4', 'Arc Alchemist'];

    private const GPU_VRAM_TYPES = ['GDDR6', 'GDDR6X', 'GDDR7'];

    public function run(): void
    {
        $this->seedCount(self::DEFAULT_COUNT);
    }

    public function seedCount(int $count, ?callable $onChunk = null): int
    {
        if ($count <= 0) {
            return 0;
        }

        $wasLogging = DB::logging();
        DB::connection()->disableQueryLog();

        try {
            if (ComponentType::whereIn('code', ['cpu', 'gpu'])->count() < 2 || Manufacturer::count() === 0) {
                $this->call(HardwareBaseSeeder::class);
            }

            $cpuTypeId = (int) ComponentType::where('code', 'cpu')->value('id');
            $gpuTypeId = (int) ComponentType::where('code', 'gpu')->value('id');

            $manufacturerIds = Manufacturer::whereIn('slug', ['intel', 'amd', 'nvidia', 'asus', 'msi', 'gigabyte'])
                ->pluck('id', 'slug')
                ->map(fn ($id) => (int) $id)
                ->all();

            $cpuManufacturerIds = array_values(array_filter([
                $manufacturerIds['intel'] ?? null,
                $manufacturerIds['amd'] ?? null,
            ]));
            if ($cpuManufacturerIds === []) {
                $cpuManufacturerIds = [(int) Manufacturer::value('id')];
            }

            $gpuManufacturerIds = array_values(array_filter([
                $manufacturerIds['nvidia'] ?? null,
                $manufacturerIds['amd'] ?? null,
                $manufacturerIds['intel'] ?? null,
                $manufacturerIds['asus'] ?? null,
                $manufacturerIds['msi'] ?? null,
                $manufacturerIds['gigabyte'] ?? null,
            ]));
            if ($gpuManufacturerIds === []) {
                $gpuManufacturerIds = [(int) Manufacturer::value('id')];
            }

            $sourceId = DataSource::where('name', 'Cave X Internal Lab')->value('id')
                ?? DataSource::value('id');
            $sourceId = $sourceId !== null ? (int) $sourceId : null;

            $startSeq = ((int) DB::table('hardware_components')->max('id')) + 1;
            $now = now()->format('Y-m-d H:i:s');
            $inserted = 0;
            $chunkIndex = 0;

            while ($inserted < $count) {
                $batchSize = min(self::CHUNK_SIZE, $count - $inserted);
                $componentRows = [];
                $specMeta = [];
                $slugs = [];

                for ($i = 0; $i < $batchSize; $i++) {
                    $seq = $startSeq + $inserted + $i;
                    $isCpu = ($seq % 2) === 0;
                    $typeCode = $isCpu ? 'cpu' : 'gpu';
                    $typeId = $isCpu ? $cpuTypeId : $gpuTypeId;
                    $mfrId = $isCpu
                        ? $cpuManufacturerIds[$seq % count($cpuManufacturerIds)]
                        : $gpuManufacturerIds[$seq % count($gpuManufacturerIds)];

                    $releaseYear = 2018 + ($seq % 8);
                    $segment = self::SEGMENTS[$seq % count(self::SEGMENTS)];
                    $model = 'SYN-'.strtoupper($typeCode).'-'.$seq;
                    $slug = 'synthetic-'.$typeCode.'-'.$seq;
                    $slugs[] = $slug;

                    if ($isCpu) {
                        $cores = [4, 6, 8, 12, 16, 24][$seq % 6];
                        $threads = $cores * 2;
                        $boostClock = 3800 + (($seq % 20) * 100);
                        $baseClock = $boostClock - 900;
                        $tdp = [65, 95, 105, 125, 170][$seq % 5];
                        $socket = self::CPU_SOCKETS[$seq % count(self::CPU_SOCKETS)];
                        $arch = self::CPU_ARCHITECTURES[$seq % count(self::CPU_ARCHITECTURES)];
                        $family = 'Synthetic CPU Series '.(($seq % 5) + 3);
                        $displayName = "Synthetic {$family} {$model}";
                        $headlineScore = round(55 + ($cores * 1.4) + (($seq % 10) * 0.8), 2);

                        $listSummary = [
                            'specs' => [
                                'socket' => $socket,
                                'cores' => "{$cores}C / {$threads}T",
                                'boost_clock_mhz' => $boostClock,
                                'tdp_w' => $tdp,
                            ],
                            'headline_score' => [
                                'metric_key' => 'gaming',
                                'score' => min(99.9, $headlineScore),
                                'confidence' => 'estimated',
                            ],
                        ];

                        $specMeta[$slug] = [
                            'kind' => 'cpu',
                            'manufacturer_id' => $mfrId,
                            'release_year' => $releaseYear,
                            'socket' => $socket,
                            'cores' => $cores,
                            'threads' => $threads,
                            'base_clock_mhz' => $baseClock,
                            'boost_clock_mhz' => $boostClock,
                            'l3_cache_mb' => (float) ($cores * 4),
                            'tdp_w' => $tdp,
                            'memory_types' => $socket === 'AM5' || $socket === 'LGA1851' ? 'DDR5' : 'DDR4',
                            'has_igpu' => ($seq % 3) !== 0,
                        ];
                    } else {
                        $vramGb = [6.0, 8.0, 12.0, 16.0, 24.0][$seq % 5];
                        $vramType = self::GPU_VRAM_TYPES[$seq % count(self::GPU_VRAM_TYPES)];
                        $boostClock = 1800 + (($seq % 12) * 80);
                        $baseClock = $boostClock - 350;
                        $tdp = [130, 170, 220, 285, 350, 450][$seq % 6];
                        $arch = self::GPU_ARCHITECTURES[$seq % count(self::GPU_ARCHITECTURES)];
                        $family = 'Synthetic GPU Series '.(($seq % 4) + 5);
                        $displayName = "Synthetic {$family} {$model}";
                        $headlineScore = round(50 + ($vramGb * 1.8) + (($seq % 15) * 0.7), 2);

                        $listSummary = [
                            'specs' => [
                                'vram_gb' => $vramGb,
                                'vram_type' => $vramType,
                                'boost_clock_mhz' => $boostClock,
                                'tdp_w' => $tdp,
                            ],
                            'headline_score' => [
                                'metric_key' => 'gaming',
                                'score' => min(99.9, $headlineScore),
                                'confidence' => 'estimated',
                            ],
                        ];

                        $specMeta[$slug] = [
                            'kind' => 'gpu',
                            'manufacturer_id' => $mfrId,
                            'release_year' => $releaseYear,
                            'vram_gb' => $vramGb,
                            'vram_type' => $vramType,
                            'memory_bus_bit' => [128, 192, 256, 384][$seq % 4],
                            'shader_units' => 2048 + (($seq % 8) * 1024),
                            'base_clock_mhz' => $baseClock,
                            'boost_clock_mhz' => $boostClock,
                            'tdp_w' => $tdp,
                            'recommended_psu_w' => $tdp + 300,
                            'pcie_version' => $releaseYear >= 2024 ? 5.0 : 4.0,
                        ];
                    }

                    $componentRows[] = [
                        'type_id' => $typeId,
                        'manufacturer_id' => $mfrId,
                        'family' => $family,
                        'model' => $model,
                        'display_name' => $displayName,
                        'slug' => $slug,
                        'codename' => 'Synthetic-'.$seq,
                        'architecture' => $arch,
                        'segment' => $segment,
                        'release_year' => $releaseYear,
                        'msrp_usd_cents' => 19900 + (($seq % 15) * 10000),
                        'list_summary_json' => json_encode($listSummary, JSON_THROW_ON_ERROR),
                        'completeness_score' => 85,
                        'data_status' => 'verified',
                        'source_id' => $sourceId,
                        'verified_at' => $now,
                        'created_at' => $now,
                        'updated_at' => $now,
                    ];
                }

                DB::table('hardware_components')->insert($componentRows);

                $idBySlug = [];
                foreach (array_chunk($slugs, 500) as $slugChunk) {
                    $pairs = DB::table('hardware_components')
                        ->whereIn('slug', $slugChunk)
                        ->pluck('id', 'slug');
                    foreach ($pairs as $s => $id) {
                        $idBySlug[$s] = (int) $id;
                    }
                }

                $cpuRows = [];
                $gpuRows = [];

                foreach ($specMeta as $slug => $meta) {
                    $componentId = $idBySlug[$slug] ?? null;
                    if ($componentId === null) {
                        continue;
                    }

                    if ($meta['kind'] === 'cpu') {
                        $cpuRows[] = [
                            'component_id' => $componentId,
                            'manufacturer_id' => $meta['manufacturer_id'],
                            'release_year' => $meta['release_year'],
                            'socket' => $meta['socket'],
                            'cores' => $meta['cores'],
                            'threads' => $meta['threads'],
                            'base_clock_mhz' => $meta['base_clock_mhz'],
                            'boost_clock_mhz' => $meta['boost_clock_mhz'],
                            'l3_cache_mb' => $meta['l3_cache_mb'],
                            'tdp_w' => $meta['tdp_w'],
                            'memory_types' => $meta['memory_types'],
                            'has_igpu' => $meta['has_igpu'],
                            'is_mobile' => false,
                            'created_at' => $now,
                            'updated_at' => $now,
                        ];
                    } else {
                        $gpuRows[] = [
                            'component_id' => $componentId,
                            'manufacturer_id' => $meta['manufacturer_id'],
                            'release_year' => $meta['release_year'],
                            'vram_gb' => $meta['vram_gb'],
                            'vram_type' => $meta['vram_type'],
                            'memory_bus_bit' => $meta['memory_bus_bit'],
                            'shader_units' => $meta['shader_units'],
                            'base_clock_mhz' => $meta['base_clock_mhz'],
                            'boost_clock_mhz' => $meta['boost_clock_mhz'],
                            'tdp_w' => $meta['tdp_w'],
                            'recommended_psu_w' => $meta['recommended_psu_w'],
                            'pcie_version' => $meta['pcie_version'],
                            'pcie_lanes' => 16,
                            'is_mobile' => false,
                            'is_integrated' => false,
                            'created_at' => $now,
                            'updated_at' => $now,
                        ];
                    }
                }

                if ($cpuRows !== []) {
                    DB::table('cpu_specs')->insert($cpuRows);
                }
                if ($gpuRows !== []) {
                    DB::table('gpu_specs')->insert($gpuRows);
                }

                $inserted += $batchSize;
                $chunkIndex++;

                if ($onChunk !== null) {
                    $onChunk($inserted, $count);
                }

                unset($componentRows, $specMeta, $slugs, $idBySlug, $cpuRows, $gpuRows);

                if (($chunkIndex % 10) === 0) {
                    gc_collect_cycles();
                }
            }

            return $inserted;
        } finally {
            if ($wasLogging) {
                DB::connection()->enableQueryLog();
            }
        }
    }
}

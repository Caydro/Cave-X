<?php

namespace App\Filament\Resources\HardwareCatalog\HardwareComponents\Schemas;

use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\TypedSpecModel;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Components\Utilities\Set;
use Filament\Schemas\Schema;
use Illuminate\Support\Str;

class HardwareComponentForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                Section::make('Core Component Details')
                    ->columns(2)
                    ->schema([
                        Select::make('type_id')
                            ->label('Component Type')
                            ->relationship('type', 'name_en')
                            ->required()
                            ->live(),
                        Select::make('manufacturer_id')
                            ->label('Manufacturer')
                            ->relationship('manufacturer', 'name')
                            ->searchable()
                            ->preload()
                            ->required(),
                        TextInput::make('model')
                            ->required()
                            ->maxLength(160)
                            ->live(onBlur: true)
                            ->afterStateUpdated(function (Set $set, Get $get, ?string $state): void {
                                if (filled($state) && blank($get('slug'))) {
                                    $set('slug', Str::slug($state));
                                }
                                if (filled($state) && blank($get('display_name'))) {
                                    $set('display_name', $state);
                                }
                            }),
                        TextInput::make('display_name')
                            ->maxLength(255),
                        TextInput::make('slug')
                            ->required()
                            ->maxLength(160)
                            ->unique(ignoreRecord: true),
                        TextInput::make('family')
                            ->maxLength(120),
                        TextInput::make('codename')
                            ->maxLength(120),
                        TextInput::make('architecture')
                            ->maxLength(120),
                        Select::make('segment')
                            ->options([
                                'budget' => 'Budget',
                                'mainstream' => 'Mainstream',
                                'performance' => 'Performance',
                                'enthusiast' => 'Enthusiast',
                                'workstation' => 'Workstation',
                                'server' => 'Server',
                                'mobile' => 'Mobile',
                                'embedded' => 'Embedded',
                            ]),
                        DatePicker::make('release_date'),
                        TextInput::make('release_year')
                            ->numeric()
                            ->minValue(1970)
                            ->maxValue(2100),
                        TextInput::make('msrp_usd_cents')
                            ->label('MSRP (USD Cents)')
                            ->numeric()
                            ->minValue(0),
                        Select::make('data_status')
                            ->label('Data Status')
                            ->options([
                                'draft' => 'Draft',
                                'verified' => 'Verified',
                                'needs_review' => 'Needs Review',
                                'deprecated' => 'Deprecated',
                            ])
                            ->default('draft')
                            ->required(),
                        Select::make('source_id')
                            ->label('Data Source')
                            ->relationship('source', 'name')
                            ->searchable()
                            ->preload(),
                        TextInput::make('image_path')
                            ->maxLength(255)
                            ->columnSpanFull(),
                    ]),

                self::cpuSection(),
                self::gpuSection(),
                self::motherboardSection(),
                self::ramSection(),
                self::storageSection(),
                self::psuSection(),
                self::caseSection(),
                self::coolerSection(),
                self::monitorSection(),
            ]);
    }

    public static function syncTypedSpec(HardwareComponent $record, array $formState): void
    {
        $typeCode = $record->resolveTypeCode();
        if (! $typeCode || ! isset(HardwareComponent::TYPE_SPEC_CLASSES[$typeCode])) {
            return;
        }

        $specClass = HardwareComponent::TYPE_SPEC_CLASSES[$typeCode];
        if (! is_subclass_of($specClass, TypedSpecModel::class)) {
            return;
        }

        $specData = $formState['typed_spec'][$typeCode] ?? null;
        if (! is_array($specData)) {
            return;
        }

        $fillable = array_flip((new $specClass)->getFillable());
        $filtered = array_intersect_key($specData, $fillable);
        unset($filtered['component_id'], $filtered['manufacturer_id'], $filtered['release_year']);

        $specClass::query()->updateOrCreate(
            ['component_id' => $record->id],
            array_merge($filtered, [
                'manufacturer_id' => $record->manufacturer_id,
                'release_year' => $record->release_year,
            ])
        );

        // Re-save component so HardwareComponentObserver refreshes completeness_score & list_summary_json.
        $record->unsetRelation(HardwareComponent::TYPE_SPEC_RELATIONS[$typeCode]);
        $record->save();
    }

    private static function selectedTypeCode(Get $get): ?string
    {
        $typeId = $get('type_id');
        if (! $typeId) {
            return null;
        }

        static $cache = [];

        return $cache[$typeId] ??= ComponentType::query()->whereKey($typeId)->value('code');
    }

    private static function cpuSection(): Section
    {
        return Section::make('CPU Specifications')
            ->columns(3)
            ->visible(fn (Get $get): bool => self::selectedTypeCode($get) === 'cpu')
            ->schema([
                TextInput::make('typed_spec.cpu.socket')->maxLength(40),
                TextInput::make('typed_spec.cpu.cores')->numeric()->minValue(1),
                TextInput::make('typed_spec.cpu.performance_cores')->numeric()->minValue(0),
                TextInput::make('typed_spec.cpu.efficiency_cores')->numeric()->minValue(0),
                TextInput::make('typed_spec.cpu.threads')->numeric()->minValue(1),
                TextInput::make('typed_spec.cpu.base_clock_mhz')->label('Base Clock (MHz)')->numeric(),
                TextInput::make('typed_spec.cpu.boost_clock_mhz')->label('Boost Clock (MHz)')->numeric(),
                TextInput::make('typed_spec.cpu.l3_cache_mb')->label('L3 Cache (MB)')->numeric(),
                TextInput::make('typed_spec.cpu.tdp_w')->label('TDP (W)')->numeric(),
                TextInput::make('typed_spec.cpu.max_turbo_power_w')->label('Max Turbo Power (W)')->numeric(),
                TextInput::make('typed_spec.cpu.process_nm')->label('Process (nm)')->numeric(),
                TextInput::make('typed_spec.cpu.memory_types')->label('Memory Types (comma-separated)')->maxLength(100),
                TextInput::make('typed_spec.cpu.max_memory_gb')->label('Max Memory (GB)')->numeric(),
                TextInput::make('typed_spec.cpu.max_memory_speed_mts')->label('Max Memory Speed (MT/s)')->numeric(),
                TextInput::make('typed_spec.cpu.pcie_version')->label('PCIe Version')->numeric(),
                TextInput::make('typed_spec.cpu.pcie_lanes')->label('PCIe Lanes')->numeric(),
                TextInput::make('typed_spec.cpu.igpu_name')->label('iGPU Name')->maxLength(120),
                Toggle::make('typed_spec.cpu.has_igpu')->label('Has iGPU'),
                Toggle::make('typed_spec.cpu.is_mobile')->label('Mobile'),
                Toggle::make('typed_spec.cpu.unlocked')->label('Unlocked'),
                Toggle::make('typed_spec.cpu.includes_cooler')->label('Includes Cooler'),
            ]);
    }

    private static function gpuSection(): Section
    {
        return Section::make('GPU Specifications')
            ->columns(3)
            ->visible(fn (Get $get): bool => self::selectedTypeCode($get) === 'gpu')
            ->schema([
                TextInput::make('typed_spec.gpu.vram_gb')->label('VRAM (GB)')->numeric(),
                TextInput::make('typed_spec.gpu.vram_type')->label('VRAM Type')->maxLength(20),
                TextInput::make('typed_spec.gpu.memory_bus_bit')->label('Memory Bus (bit)')->numeric(),
                TextInput::make('typed_spec.gpu.memory_bandwidth_gbs')->label('Bandwidth (GB/s)')->numeric(),
                TextInput::make('typed_spec.gpu.shader_units')->numeric(),
                TextInput::make('typed_spec.gpu.rt_cores')->numeric(),
                TextInput::make('typed_spec.gpu.tensor_cores')->numeric(),
                TextInput::make('typed_spec.gpu.base_clock_mhz')->label('Base Clock (MHz)')->numeric(),
                TextInput::make('typed_spec.gpu.boost_clock_mhz')->label('Boost Clock (MHz)')->numeric(),
                TextInput::make('typed_spec.gpu.tdp_w')->label('TDP (W)')->numeric(),
                TextInput::make('typed_spec.gpu.recommended_psu_w')->label('Recommended PSU (W)')->numeric(),
                TextInput::make('typed_spec.gpu.pcie_version')->label('PCIe Version')->numeric(),
                TextInput::make('typed_spec.gpu.pcie_lanes')->label('PCIe Lanes')->numeric(),
                TextInput::make('typed_spec.gpu.power_connectors')->maxLength(80),
                TextInput::make('typed_spec.gpu.length_mm')->label('Length (mm)')->numeric(),
                TextInput::make('typed_spec.gpu.slot_width')->numeric(),
                TextInput::make('typed_spec.gpu.video_encoders')->maxLength(120),
                TextInput::make('typed_spec.gpu.max_displays')->numeric(),
                Toggle::make('typed_spec.gpu.is_mobile')->label('Mobile'),
                Toggle::make('typed_spec.gpu.is_integrated')->label('Integrated'),
            ]);
    }

    private static function motherboardSection(): Section
    {
        return Section::make('Motherboard Specifications')
            ->columns(3)
            ->visible(fn (Get $get): bool => self::selectedTypeCode($get) === 'motherboard')
            ->schema([
                TextInput::make('typed_spec.motherboard.socket')->maxLength(40),
                TextInput::make('typed_spec.motherboard.chipset')->maxLength(60),
                TextInput::make('typed_spec.motherboard.form_factor')->maxLength(30),
                TextInput::make('typed_spec.motherboard.memory_type')->maxLength(20),
                TextInput::make('typed_spec.motherboard.memory_slots')->numeric(),
                TextInput::make('typed_spec.motherboard.max_memory_gb')->label('Max Memory (GB)')->numeric(),
                TextInput::make('typed_spec.motherboard.max_memory_speed')->label('Max Memory Speed (MT/s)')->numeric(),
                TextInput::make('typed_spec.motherboard.m2_slots')->label('M.2 Slots')->numeric(),
                TextInput::make('typed_spec.motherboard.sata_ports')->label('SATA Ports')->numeric(),
                TextInput::make('typed_spec.motherboard.pcie_x16_version')->label('PCIe x16 Version')->numeric(),
                TextInput::make('typed_spec.motherboard.pcie_x16_slots')->label('PCIe x16 Slots')->numeric(),
                TextInput::make('typed_spec.motherboard.wifi')->maxLength(40),
                TextInput::make('typed_spec.motherboard.vrm_quality_tier')->label('VRM Tier (1-5)')->numeric()->minValue(1)->maxValue(5),
            ]);
    }

    private static function ramSection(): Section
    {
        return Section::make('RAM Specifications')
            ->columns(3)
            ->visible(fn (Get $get): bool => self::selectedTypeCode($get) === 'ram')
            ->schema([
                TextInput::make('typed_spec.ram.type')->maxLength(20),
                TextInput::make('typed_spec.ram.capacity_gb')->label('Capacity (GB)')->numeric(),
                TextInput::make('typed_spec.ram.modules')->numeric(),
                TextInput::make('typed_spec.ram.speed_mts')->label('Speed (MT/s)')->numeric(),
                TextInput::make('typed_spec.ram.cas_latency')->numeric(),
                TextInput::make('typed_spec.ram.voltage')->numeric(),
                Select::make('typed_spec.ram.form_factor')->options([
                    'DIMM' => 'DIMM',
                    'SODIMM' => 'SODIMM',
                ]),
                TextInput::make('typed_spec.ram.height_mm')->label('Height (mm)')->numeric(),
                Toggle::make('typed_spec.ram.ecc')->label('ECC'),
            ]);
    }

    private static function storageSection(): Section
    {
        return Section::make('Storage Specifications')
            ->columns(3)
            ->visible(fn (Get $get): bool => self::selectedTypeCode($get) === 'storage')
            ->schema([
                Select::make('typed_spec.storage.kind')->options([
                    'nvme' => 'NVMe',
                    'sata_ssd' => 'SATA SSD',
                    'hdd' => 'HDD',
                ]),
                TextInput::make('typed_spec.storage.interface')->maxLength(40),
                TextInput::make('typed_spec.storage.form_factor')->maxLength(30),
                TextInput::make('typed_spec.storage.capacity_gb')->label('Capacity (GB)')->numeric(),
                TextInput::make('typed_spec.storage.seq_read_mbs')->label('Seq Read (MB/s)')->numeric(),
                TextInput::make('typed_spec.storage.seq_write_mbs')->label('Seq Write (MB/s)')->numeric(),
                TextInput::make('typed_spec.storage.rand_read_iops')->label('Rand Read (IOPS)')->numeric(),
                TextInput::make('typed_spec.storage.rand_write_iops')->label('Rand Write (IOPS)')->numeric(),
                TextInput::make('typed_spec.storage.endurance_tbw')->label('Endurance (TBW)')->numeric(),
                TextInput::make('typed_spec.storage.pcie_version')->label('PCIe Version')->numeric(),
                Toggle::make('typed_spec.storage.dram_cache')->label('DRAM Cache'),
            ]);
    }

    private static function psuSection(): Section
    {
        return Section::make('PSU Specifications')
            ->columns(3)
            ->visible(fn (Get $get): bool => self::selectedTypeCode($get) === 'psu')
            ->schema([
                TextInput::make('typed_spec.psu.wattage')->label('Wattage (W)')->numeric(),
                TextInput::make('typed_spec.psu.efficiency_rating')->maxLength(30),
                TextInput::make('typed_spec.psu.modular')->maxLength(20),
                TextInput::make('typed_spec.psu.form_factor')->maxLength(30),
                TextInput::make('typed_spec.psu.pcie_connectors')->label('PCIe Connectors')->numeric(),
                TextInput::make('typed_spec.psu.eps_connectors')->label('EPS Connectors')->numeric(),
                TextInput::make('typed_spec.psu.atx_version')->label('ATX Version')->maxLength(20),
            ]);
    }

    private static function caseSection(): Section
    {
        return Section::make('Case Specifications')
            ->columns(3)
            ->visible(fn (Get $get): bool => self::selectedTypeCode($get) === 'case')
            ->schema([
                TextInput::make('typed_spec.case.form_factors_supported')->maxLength(120),
                TextInput::make('typed_spec.case.max_gpu_length_mm')->label('Max GPU Length (mm)')->numeric(),
                TextInput::make('typed_spec.case.max_cooler_height_mm')->label('Max Cooler Height (mm)')->numeric(),
                TextInput::make('typed_spec.case.radiator_support')->maxLength(120),
                TextInput::make('typed_spec.case.drive_bays')->maxLength(80),
                TextInput::make('typed_spec.case.fans_included')->numeric(),
            ]);
    }

    private static function coolerSection(): Section
    {
        return Section::make('Cooler Specifications')
            ->columns(3)
            ->visible(fn (Get $get): bool => self::selectedTypeCode($get) === 'cooler')
            ->schema([
                Select::make('typed_spec.cooler.kind')->options([
                    'air' => 'Air',
                    'aio' => 'AIO Liquid',
                ]),
                TextInput::make('typed_spec.cooler.socket_support')->maxLength(200),
                TextInput::make('typed_spec.cooler.height_mm')->label('Height (mm)')->numeric(),
                TextInput::make('typed_spec.cooler.radiator_size_mm')->label('Radiator Size (mm)')->numeric(),
                TextInput::make('typed_spec.cooler.tdp_rating_w')->label('TDP Rating (W)')->numeric(),
                TextInput::make('typed_spec.cooler.fan_size_mm')->label('Fan Size (mm)')->numeric(),
            ]);
    }

    private static function monitorSection(): Section
    {
        return Section::make('Monitor Specifications')
            ->columns(3)
            ->visible(fn (Get $get): bool => self::selectedTypeCode($get) === 'monitor')
            ->schema([
                TextInput::make('typed_spec.monitor.resolution')->maxLength(30),
                TextInput::make('typed_spec.monitor.refresh_hz')->label('Refresh Rate (Hz)')->numeric(),
                TextInput::make('typed_spec.monitor.panel_type')->maxLength(30),
                TextInput::make('typed_spec.monitor.size_in')->label('Size (in)')->numeric(),
                TextInput::make('typed_spec.monitor.hdr')->label('HDR')->maxLength(40),
                TextInput::make('typed_spec.monitor.color_gamut_srgb_pct')->label('sRGB (%)')->numeric(),
                TextInput::make('typed_spec.monitor.response_ms')->label('Response (ms)')->numeric(),
            ]);
    }
}

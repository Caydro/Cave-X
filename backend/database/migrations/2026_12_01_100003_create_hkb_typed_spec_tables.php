<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('cpu_specs', function (Blueprint $table) {
            $table->unsignedBigInteger('component_id')->primary();
            $table->unsignedBigInteger('manufacturer_id');
            $table->unsignedSmallInteger('release_year')->nullable();
            $table->string('socket', 40)->nullable();
            $table->unsignedSmallInteger('cores')->nullable();
            $table->unsignedSmallInteger('performance_cores')->nullable();
            $table->unsignedSmallInteger('efficiency_cores')->nullable();
            $table->unsignedSmallInteger('threads')->nullable();
            $table->unsignedInteger('base_clock_mhz')->nullable();
            $table->unsignedInteger('boost_clock_mhz')->nullable();
            $table->decimal('l3_cache_mb', 6, 2)->nullable();
            $table->unsignedSmallInteger('tdp_w')->nullable();
            $table->unsignedSmallInteger('max_turbo_power_w')->nullable();
            $table->unsignedSmallInteger('process_nm')->nullable();
            if (DB::getDriverName() === 'sqlite') {
                $table->string('memory_types', 100)->nullable();
            } else {
                $table->set('memory_types', ['DDR3', 'DDR4', 'DDR5', 'LPDDR4', 'LPDDR4X', 'LPDDR5', 'LPDDR5X'])->nullable();
            }
            $table->unsignedSmallInteger('max_memory_gb')->nullable();
            $table->unsignedInteger('max_memory_speed_mts')->nullable();
            $table->decimal('pcie_version', 2, 1)->nullable();
            $table->unsignedSmallInteger('pcie_lanes')->nullable();
            $table->boolean('has_igpu')->nullable();
            $table->string('igpu_name', 120)->nullable();
            $table->boolean('is_mobile')->default(false);
            $table->boolean('unlocked')->nullable();
            $table->boolean('includes_cooler')->nullable();
            $table->timestamps();

            $table->foreign('component_id')->references('id')->on('hardware_components')->cascadeOnDelete();
            $table->foreign('manufacturer_id')->references('id')->on('manufacturers')->restrictOnDelete();

            $table->index(['socket', 'release_year', 'component_id'], 'idx_cpu_socket_year_id');
            $table->index(['cores', 'release_year', 'component_id'], 'idx_cpu_cores_year_id');
            $table->index(['manufacturer_id', 'release_year', 'component_id'], 'idx_cpu_mfr_year_id');
            $table->index('tdp_w', 'idx_cpu_tdp');
        });

        Schema::create('gpu_specs', function (Blueprint $table) {
            $table->unsignedBigInteger('component_id')->primary();
            $table->unsignedBigInteger('manufacturer_id');
            $table->unsignedSmallInteger('release_year')->nullable();
            $table->decimal('vram_gb', 5, 1)->nullable();
            $table->string('vram_type', 20)->nullable();
            $table->unsignedSmallInteger('memory_bus_bit')->nullable();
            $table->decimal('memory_bandwidth_gbs', 7, 1)->nullable();
            $table->unsignedInteger('shader_units')->nullable();
            $table->unsignedSmallInteger('rt_cores')->nullable();
            $table->unsignedSmallInteger('tensor_cores')->nullable();
            $table->unsignedInteger('base_clock_mhz')->nullable();
            $table->unsignedInteger('boost_clock_mhz')->nullable();
            $table->unsignedSmallInteger('tdp_w')->nullable();
            $table->unsignedSmallInteger('recommended_psu_w')->nullable();
            $table->decimal('pcie_version', 2, 1)->nullable();
            $table->unsignedSmallInteger('pcie_lanes')->nullable();
            $table->string('power_connectors', 80)->nullable();
            $table->unsignedSmallInteger('length_mm')->nullable();
            $table->decimal('slot_width', 2, 1)->nullable();
            $table->boolean('is_mobile')->default(false);
            $table->boolean('is_integrated')->default(false);
            $table->string('video_encoders', 120)->nullable();
            $table->unsignedTinyInteger('max_displays')->nullable();
            $table->timestamps();

            $table->foreign('component_id')->references('id')->on('hardware_components')->cascadeOnDelete();
            $table->foreign('manufacturer_id')->references('id')->on('manufacturers')->restrictOnDelete();

            $table->index(['vram_gb', 'release_year', 'component_id'], 'idx_gpu_vram_year_id');
            $table->index(['manufacturer_id', 'release_year', 'component_id'], 'idx_gpu_mfr_year_id');
            $table->index('tdp_w', 'idx_gpu_tdp');
        });

        Schema::create('motherboard_specs', function (Blueprint $table) {
            $table->unsignedBigInteger('component_id')->primary();
            $table->unsignedBigInteger('manufacturer_id');
            $table->unsignedSmallInteger('release_year')->nullable();
            $table->string('socket', 40)->nullable();
            $table->string('chipset', 60)->nullable();
            $table->string('form_factor', 30)->nullable();
            $table->string('memory_type', 20)->nullable();
            $table->unsignedTinyInteger('memory_slots')->nullable();
            $table->unsignedSmallInteger('max_memory_gb')->nullable();
            $table->unsignedInteger('max_memory_speed')->nullable();
            $table->unsignedTinyInteger('m2_slots')->nullable();
            $table->unsignedTinyInteger('sata_ports')->nullable();
            $table->decimal('pcie_x16_version', 2, 1)->nullable();
            $table->unsignedTinyInteger('pcie_x16_slots')->nullable();
            $table->string('wifi', 40)->nullable();
            $table->unsignedTinyInteger('vrm_quality_tier')->nullable();
            $table->timestamps();

            $table->foreign('component_id')->references('id')->on('hardware_components')->cascadeOnDelete();
            $table->foreign('manufacturer_id')->references('id')->on('manufacturers')->restrictOnDelete();

            $table->index(['socket', 'memory_type', 'release_year', 'component_id'], 'idx_mobo_socket_mem_year_id');
            $table->index(['form_factor', 'release_year', 'component_id'], 'idx_mobo_ff_year_id');
            $table->index(['manufacturer_id', 'release_year', 'component_id'], 'idx_mobo_mfr_year_id');
        });

        Schema::create('ram_specs', function (Blueprint $table) {
            $table->unsignedBigInteger('component_id')->primary();
            $table->unsignedBigInteger('manufacturer_id');
            $table->unsignedSmallInteger('release_year')->nullable();
            $table->string('type', 20)->nullable();
            $table->unsignedSmallInteger('capacity_gb')->nullable();
            $table->unsignedTinyInteger('modules')->nullable();
            $table->unsignedInteger('speed_mts')->nullable();
            $table->unsignedTinyInteger('cas_latency')->nullable();
            $table->decimal('voltage', 4, 2)->nullable();
            $table->enum('form_factor', ['DIMM', 'SODIMM'])->nullable();
            $table->boolean('ecc')->default(false);
            $table->unsignedSmallInteger('height_mm')->nullable();
            $table->timestamps();

            $table->foreign('component_id')->references('id')->on('hardware_components')->cascadeOnDelete();
            $table->foreign('manufacturer_id')->references('id')->on('manufacturers')->restrictOnDelete();

            $table->index(['type', 'capacity_gb', 'speed_mts', 'component_id'], 'idx_ram_type_cap_speed_id');
            $table->index(['form_factor', 'release_year', 'component_id'], 'idx_ram_ff_year_id');
            $table->index(['manufacturer_id', 'release_year', 'component_id'], 'idx_ram_mfr_year_id');
        });

        Schema::create('storage_specs', function (Blueprint $table) {
            $table->unsignedBigInteger('component_id')->primary();
            $table->unsignedBigInteger('manufacturer_id');
            $table->unsignedSmallInteger('release_year')->nullable();
            $table->enum('kind', ['nvme', 'sata_ssd', 'hdd'])->nullable();
            $table->string('interface', 40)->nullable();
            $table->string('form_factor', 30)->nullable();
            $table->unsignedInteger('capacity_gb')->nullable();
            $table->unsignedInteger('seq_read_mbs')->nullable();
            $table->unsignedInteger('seq_write_mbs')->nullable();
            $table->unsignedInteger('rand_read_iops')->nullable();
            $table->unsignedInteger('rand_write_iops')->nullable();
            $table->unsignedInteger('endurance_tbw')->nullable();
            $table->boolean('dram_cache')->nullable();
            $table->decimal('pcie_version', 2, 1)->nullable();
            $table->timestamps();

            $table->foreign('component_id')->references('id')->on('hardware_components')->cascadeOnDelete();
            $table->foreign('manufacturer_id')->references('id')->on('manufacturers')->restrictOnDelete();

            $table->index(['kind', 'capacity_gb', 'release_year', 'component_id'], 'idx_storage_kind_cap_year_id');
            $table->index(['form_factor', 'release_year', 'component_id'], 'idx_storage_ff_year_id');
            $table->index(['manufacturer_id', 'release_year', 'component_id'], 'idx_storage_mfr_year_id');
        });

        Schema::create('psu_specs', function (Blueprint $table) {
            $table->unsignedBigInteger('component_id')->primary();
            $table->unsignedBigInteger('manufacturer_id');
            $table->unsignedSmallInteger('release_year')->nullable();
            $table->unsignedSmallInteger('wattage')->nullable();
            $table->string('efficiency_rating', 30)->nullable();
            $table->string('modular', 20)->nullable();
            $table->string('form_factor', 30)->nullable();
            $table->unsignedTinyInteger('pcie_connectors')->nullable();
            $table->unsignedTinyInteger('eps_connectors')->nullable();
            $table->string('atx_version', 20)->nullable();
            $table->timestamps();

            $table->foreign('component_id')->references('id')->on('hardware_components')->cascadeOnDelete();
            $table->foreign('manufacturer_id')->references('id')->on('manufacturers')->restrictOnDelete();

            $table->index(['wattage', 'release_year', 'component_id'], 'idx_psu_wattage_year_id');
            $table->index(['form_factor', 'wattage', 'component_id'], 'idx_psu_ff_wattage_id');
            $table->index(['manufacturer_id', 'release_year', 'component_id'], 'idx_psu_mfr_year_id');
        });

        Schema::create('case_specs', function (Blueprint $table) {
            $table->unsignedBigInteger('component_id')->primary();
            $table->unsignedBigInteger('manufacturer_id');
            $table->unsignedSmallInteger('release_year')->nullable();
            $table->string('form_factors_supported', 120)->nullable();
            $table->unsignedSmallInteger('max_gpu_length_mm')->nullable();
            $table->unsignedSmallInteger('max_cooler_height_mm')->nullable();
            $table->string('radiator_support', 120)->nullable();
            $table->string('drive_bays', 80)->nullable();
            $table->unsignedTinyInteger('fans_included')->nullable();
            $table->timestamps();

            $table->foreign('component_id')->references('id')->on('hardware_components')->cascadeOnDelete();
            $table->foreign('manufacturer_id')->references('id')->on('manufacturers')->restrictOnDelete();

            $table->index(['max_gpu_length_mm', 'max_cooler_height_mm', 'component_id'], 'idx_case_clearances_id');
            $table->index(['manufacturer_id', 'release_year', 'component_id'], 'idx_case_mfr_year_id');
        });

        Schema::create('cooler_specs', function (Blueprint $table) {
            $table->unsignedBigInteger('component_id')->primary();
            $table->unsignedBigInteger('manufacturer_id');
            $table->unsignedSmallInteger('release_year')->nullable();
            $table->enum('kind', ['air', 'aio'])->nullable();
            $table->string('socket_support', 200)->nullable();
            $table->unsignedSmallInteger('height_mm')->nullable();
            $table->unsignedSmallInteger('radiator_size_mm')->nullable();
            $table->unsignedSmallInteger('tdp_rating_w')->nullable();
            $table->unsignedSmallInteger('fan_size_mm')->nullable();
            $table->timestamps();

            $table->foreign('component_id')->references('id')->on('hardware_components')->cascadeOnDelete();
            $table->foreign('manufacturer_id')->references('id')->on('manufacturers')->restrictOnDelete();

            $table->index(['kind', 'tdp_rating_w', 'release_year', 'component_id'], 'idx_cooler_kind_tdp_year_id');
            $table->index(['height_mm', 'radiator_size_mm', 'component_id'], 'idx_cooler_size_id');
            $table->index(['manufacturer_id', 'release_year', 'component_id'], 'idx_cooler_mfr_year_id');
        });

        Schema::create('monitor_specs', function (Blueprint $table) {
            $table->unsignedBigInteger('component_id')->primary();
            $table->unsignedBigInteger('manufacturer_id');
            $table->unsignedSmallInteger('release_year')->nullable();
            $table->string('resolution', 30)->nullable();
            $table->unsignedSmallInteger('refresh_hz')->nullable();
            $table->string('panel_type', 30)->nullable();
            $table->decimal('size_in', 4, 1)->nullable();
            $table->string('hdr', 40)->nullable();
            $table->unsignedSmallInteger('color_gamut_srgb_pct')->nullable();
            $table->decimal('response_ms', 4, 2)->nullable();
            $table->timestamps();

            $table->foreign('component_id')->references('id')->on('hardware_components')->cascadeOnDelete();
            $table->foreign('manufacturer_id')->references('id')->on('manufacturers')->restrictOnDelete();

            $table->index(['resolution', 'refresh_hz', 'release_year', 'component_id'], 'idx_monitor_res_hz_year_id');
            $table->index(['panel_type', 'size_in', 'component_id'], 'idx_monitor_panel_size_id');
            $table->index(['manufacturer_id', 'release_year', 'component_id'], 'idx_monitor_mfr_year_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('monitor_specs');
        Schema::dropIfExists('cooler_specs');
        Schema::dropIfExists('case_specs');
        Schema::dropIfExists('psu_specs');
        Schema::dropIfExists('storage_specs');
        Schema::dropIfExists('ram_specs');
        Schema::dropIfExists('motherboard_specs');
        Schema::dropIfExists('gpu_specs');
        Schema::dropIfExists('cpu_specs');
    }
};

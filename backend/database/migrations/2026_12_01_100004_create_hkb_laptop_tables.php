<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('laptop_models', function (Blueprint $table) {
            $table->unsignedBigInteger('component_id')->primary();
            $table->string('series', 120)->nullable();
            $table->enum('category', [
                'ultrabook',
                'business',
                'gaming',
                'creator',
                'budget',
                'workstation',
                '2in1',
                'chromebook',
            ])->nullable();
            $table->decimal('screen_size_in', 3, 1)->nullable();
            $table->string('resolution', 20)->nullable();
            $table->unsignedSmallInteger('refresh_hz')->nullable();
            $table->string('panel_type', 40)->nullable();
            $table->unsignedTinyInteger('srgb_pct')->nullable();
            $table->decimal('weight_kg', 4, 2)->nullable();
            $table->decimal('battery_wh', 5, 1)->nullable();
            $table->unsignedSmallInteger('charger_w')->nullable();
            $table->json('ports_json')->nullable();
            $table->boolean('upgradeable_ram')->nullable();
            $table->boolean('upgradeable_storage')->nullable();
            $table->unsignedTinyInteger('cooling_tier')->nullable();
            $table->string('keyboard_layouts', 120)->nullable();
            $table->timestamps();

            $table->foreign('component_id')->references('id')->on('hardware_components')->cascadeOnDelete();
        });

        Schema::create('laptop_configurations', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('laptop_id');
            $table->string('sku', 100)->nullable();
            $table->foreignId('cpu_id')->constrained('hardware_components')->restrictOnDelete();
            $table->foreignId('gpu_id')->nullable()->constrained('hardware_components')->nullOnDelete();
            $table->unsignedSmallInteger('ram_gb');
            $table->string('ram_type', 20)->nullable();
            $table->unsignedInteger('ram_speed_mts')->nullable();
            $table->boolean('ram_soldered')->nullable();
            $table->unsignedInteger('storage_gb');
            $table->string('storage_kind', 20)->nullable();
            $table->unsignedSmallInteger('gpu_tgp_w')->nullable();
            $table->string('region', 40)->nullable();
            $table->timestamps();

            $table->index('laptop_id', 'idx_laptop');
            $table->foreign('laptop_id')->references('component_id')->on('laptop_models')->cascadeOnDelete();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('laptop_configurations');
        Schema::dropIfExists('laptop_models');
    }
};

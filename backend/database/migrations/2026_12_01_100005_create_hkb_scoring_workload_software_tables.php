<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('component_scores', function (Blueprint $table) {
            $table->id();
            $table->foreignId('component_id')->constrained('hardware_components')->cascadeOnDelete();
            $table->string('metric_key', 60);
            $table->decimal('raw_value', 14, 3)->nullable();
            $table->decimal('normalized_score', 5, 2);
            $table->enum('confidence', ['measured', 'derived', 'estimated']);
            $table->unsignedSmallInteger('scoring_version');
            $table->foreignId('source_id')->nullable()->constrained('data_sources')->nullOnDelete();
            $table->timestamps();

            $table->unique(['component_id', 'metric_key', 'scoring_version'], 'uq_score');
            $table->index(['metric_key', 'normalized_score'], 'idx_metric_score');
        });

        Schema::create('architecture_factors', function (Blueprint $table) {
            $table->id();
            $table->string('type_code', 40);
            $table->string('architecture', 120);
            $table->decimal('ipc_or_efficiency_factor', 5, 3)->default(1.000);
            $table->string('notes', 255)->nullable();
            $table->timestamps();

            $table->unique(['type_code', 'architecture'], 'uq_arch');
        });

        Schema::create('workload_profiles', function (Blueprint $table) {
            $table->smallIncrements('id');
            $table->string('code', 60)->unique();
            $table->string('name_en', 120);
            $table->string('name_ar', 120);
            $table->text('description_en')->nullable();
            $table->text('description_ar')->nullable();
            $table->string('icon', 60)->nullable();
            $table->boolean('is_core_mvp')->default(true);
            $table->boolean('is_active')->default(true);
            $table->unsignedSmallInteger('ruleset_version')->default(1);
            $table->timestamps();
        });

        Schema::create('workload_metric_weights', function (Blueprint $table) {
            $table->unsignedSmallInteger('workload_id');
            $table->string('metric_key', 60);
            $table->decimal('weight', 4, 3);
            $table->timestamps();

            $table->primary(['workload_id', 'metric_key']);
            $table->foreign('workload_id')->references('id')->on('workload_profiles')->cascadeOnDelete();
        });

        Schema::create('workload_requirements', function (Blueprint $table) {
            $table->id();
            $table->unsignedSmallInteger('workload_id');
            $table->string('requirement_key', 60);
            $table->decimal('min_value', 10, 2)->nullable();
            $table->decimal('recommended_value', 10, 2)->nullable();
            $table->decimal('ideal_value', 10, 2)->nullable();
            $table->enum('severity', ['blocker', 'major', 'minor'])->default('major');
            $table->string('explanation_en', 500)->nullable();
            $table->string('explanation_ar', 500)->nullable();
            $table->timestamps();

            $table->foreign('workload_id')->references('id')->on('workload_profiles')->cascadeOnDelete();
        });

        Schema::create('software_titles', function (Blueprint $table) {
            $table->id();
            $table->string('name', 200);
            $table->enum('kind', ['game', 'creative', 'dev', 'office', 'cad', 'ai', 'other']);
            $table->string('vendor', 150)->nullable();
            $table->unsignedSmallInteger('release_year')->nullable();
            $table->unsignedSmallInteger('workload_id')->nullable();
            $table->timestamps();

            $table->index(['kind', 'name'], 'idx_kind_name');
            $table->foreign('workload_id')->references('id')->on('workload_profiles')->nullOnDelete();
        });

        Schema::create('software_requirements', function (Blueprint $table) {
            $table->id();
            $table->foreignId('software_id')->constrained('software_titles')->cascadeOnDelete();
            $table->enum('tier', ['minimum', 'recommended', 'high', 'ultra']);
            $table->string('target_resolution', 20)->nullable();
            $table->unsignedSmallInteger('target_fps')->nullable();
            $table->decimal('min_cpu_single', 5, 2)->nullable();
            $table->decimal('min_cpu_multi', 5, 2)->nullable();
            $table->decimal('min_gpu_score', 5, 2)->nullable();
            $table->decimal('min_vram_gb', 5, 1)->nullable();
            $table->unsignedSmallInteger('min_ram_gb')->nullable();
            $table->unsignedInteger('storage_gb')->nullable();
            $table->boolean('needs_ssd')->nullable();
            $table->foreignId('source_id')->nullable()->constrained('data_sources')->nullOnDelete();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('software_requirements');
        Schema::dropIfExists('software_titles');
        Schema::dropIfExists('workload_requirements');
        Schema::dropIfExists('workload_metric_weights');
        Schema::dropIfExists('workload_profiles');
        Schema::dropIfExists('architecture_factors');
        Schema::dropIfExists('component_scores');
    }
};

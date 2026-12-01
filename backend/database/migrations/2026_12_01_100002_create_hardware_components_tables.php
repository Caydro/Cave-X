<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('hardware_components', function (Blueprint $table) {
            $table->id();
            $table->unsignedSmallInteger('type_id');
            $table->foreignId('manufacturer_id')->constrained('manufacturers')->restrictOnDelete();
            $table->string('family', 120)->nullable();
            $table->string('model', 160);
            $table->string('display_name', 255);
            $table->string('slug', 280)->unique();
            $table->string('codename', 120)->nullable();
            $table->string('architecture', 120)->nullable();
            $table->enum('segment', [
                'budget',
                'mainstream',
                'performance',
                'enthusiast',
                'workstation',
                'server',
                'mobile',
                'embedded',
            ])->nullable();
            $table->date('release_date')->nullable();
            $table->unsignedSmallInteger('release_year')->nullable();
            $table->unsignedInteger('msrp_usd_cents')->nullable();
            $table->unsignedBigInteger('predecessor_id')->nullable();
            $table->unsignedBigInteger('successor_id')->nullable();
            $table->string('image_path', 255)->nullable();
            $table->json('list_summary_json')->nullable();
            $table->json('specs_json')->nullable();
            $table->unsignedTinyInteger('completeness_score')->default(0);
            $table->enum('data_status', ['draft', 'verified', 'needs_review', 'deprecated'])->default('draft');
            $table->foreignId('source_id')->nullable()->constrained('data_sources')->nullOnDelete();
            $table->timestamp('verified_at')->nullable();
            $table->timestamps();
            $table->softDeletes();

            $table->foreign('type_id')->references('id')->on('component_types')->restrictOnDelete();
            $table->foreign('predecessor_id')->references('id')->on('hardware_components')->nullOnDelete();
            $table->foreign('successor_id')->references('id')->on('hardware_components')->nullOnDelete();

            $table->unique(['type_id', 'manufacturer_id', 'model'], 'uq_component_identity');
            $table->index(['type_id', 'data_status', 'release_year', 'id'], 'idx_type_status_year_id');
            $table->index(['type_id', 'segment', 'id'], 'idx_type_segment_id');
            $table->index(['manufacturer_id', 'type_id', 'release_year', 'id'], 'idx_mfr_type_year_id');

            if (DB::getDriverName() !== 'sqlite') {
                $table->fullText(['display_name', 'family', 'model'], 'ft_display_name');
            }
        });

        Schema::create('component_aliases', function (Blueprint $table) {
            $table->id();
            $table->foreignId('component_id')->constrained('hardware_components')->cascadeOnDelete();
            $table->string('alias', 200);
            $table->timestamps();

            $table->index('alias', 'idx_alias');
            if (DB::getDriverName() !== 'sqlite') {
                $table->fullText('alias', 'ft_alias');
            }
        });

        Schema::create('store_product_hardware_links', function (Blueprint $table) {
            $table->id();
            $table->foreignId('store_product_id')->constrained('products')->cascadeOnDelete();
            $table->foreignId('hardware_component_id')->constrained('hardware_components')->cascadeOnDelete();
            $table->boolean('is_primary')->default(true);
            $table->string('notes', 255)->nullable();
            $table->timestamps();

            $table->unique(['store_product_id', 'hardware_component_id'], 'uq_store_product_hw_link');
            $table->index('hardware_component_id', 'idx_hw_component_link');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('store_product_hardware_links');
        Schema::dropIfExists('component_aliases');
        Schema::dropIfExists('hardware_components');
    }
};

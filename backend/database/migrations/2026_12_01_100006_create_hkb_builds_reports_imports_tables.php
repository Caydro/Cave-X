<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('user_builds', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('name', 150);
            $table->enum('kind', ['custom_desktop', 'my_pc', 'laptop']);
            $table->foreignId('laptop_configuration_id')->nullable()->constrained('laptop_configurations')->nullOnDelete();
            $table->char('share_token', 32)->nullable()->unique();
            $table->boolean('is_public')->default(false);
            $table->timestamps();
        });

        Schema::create('user_build_items', function (Blueprint $table) {
            $table->unsignedBigInteger('build_id');
            $table->string('slot', 30);
            $table->foreignId('component_id')->constrained('hardware_components')->restrictOnDelete();
            $table->unsignedTinyInteger('quantity')->default(1);
            $table->timestamps();

            $table->primary(['build_id', 'slot']);
            $table->foreign('build_id')->references('id')->on('user_builds')->cascadeOnDelete();
        });

        Schema::create('build_reports', function (Blueprint $table) {
            $table->id();
            $table->foreignId('build_id')->nullable()->constrained('user_builds')->nullOnDelete();
            $table->char('build_hash', 64);
            $table->unsignedSmallInteger('scoring_version');
            $table->unsignedSmallInteger('ruleset_version');
            $table->char('locale', 2);
            $table->json('report_json');
            $table->timestamp('generated_at');
            $table->timestamps();

            $table->unique(['build_hash', 'scoring_version', 'ruleset_version', 'locale'], 'uq_report');
        });

        Schema::create('import_batches', function (Blueprint $table) {
            $table->id();
            $table->foreignId('source_id')->constrained('data_sources')->restrictOnDelete();
            $table->string('type_code', 40);
            $table->string('file_name', 255)->nullable();
            $table->enum('status', ['uploaded', 'validating', 'importing', 'completed', 'failed']);
            $table->unsignedInteger('total_rows')->default(0);
            $table->unsignedInteger('inserted')->default(0);
            $table->unsignedInteger('updated')->default(0);
            $table->unsignedInteger('skipped')->default(0);
            $table->unsignedInteger('failed')->default(0);
            $table->string('error_report_path', 255)->nullable();
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('import_batches');
        Schema::dropIfExists('build_reports');
        Schema::dropIfExists('user_build_items');
        Schema::dropIfExists('user_builds');
    }
};

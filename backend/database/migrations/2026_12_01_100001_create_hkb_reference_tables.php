<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('manufacturers', function (Blueprint $table) {
            $table->id();
            $table->string('name', 120);
            $table->string('slug', 140)->unique();
            $table->string('website', 255)->nullable();
            $table->string('logo_path', 255)->nullable();
            $table->timestamps();
        });

        Schema::create('component_types', function (Blueprint $table) {
            $table->smallIncrements('id');
            $table->string('code', 40)->unique();
            $table->string('name_en', 80);
            $table->string('name_ar', 80);
            $table->timestamps();
        });

        Schema::create('data_sources', function (Blueprint $table) {
            $table->id();
            $table->string('name', 150);
            $table->enum('type', [
                'manufacturer',
                'licensed_dataset',
                'manual',
                'community',
                'internal_benchmark',
            ]);
            $table->string('license_note', 500)->nullable();
            $table->string('url', 500)->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('data_sources');
        Schema::dropIfExists('component_types');
        Schema::dropIfExists('manufacturers');
    }
};

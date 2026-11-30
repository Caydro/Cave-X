<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('saved_builds', function (Blueprint $table) {
            $table->id();
            $table->uuid('uuid')->unique();
            $table->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('share_code', 24)->unique();
            $table->string('title')->default('Custom Gaming Rig');
            $table->text('description')->nullable();
            $table->unsignedBigInteger('total_price_piastres')->default(0);
            $table->unsignedInteger('total_tdp_watts')->default(0);
            $table->unsignedInteger('recommended_psu_watts')->default(0);
            $table->boolean('is_compatible')->default(true);
            $table->json('compatibility_notes')->nullable();
            $table->timestamps();

            $table->index(['user_id', 'created_at']);
        });

        Schema::create('saved_build_items', function (Blueprint $table) {
            $table->id();
            $table->foreignId('saved_build_id')->constrained('saved_builds')->cascadeOnDelete();
            $table->foreignId('product_id')->constrained('products')->cascadeOnDelete();
            $table->string('slot_key', 32); // cpu, motherboard, ram, gpu, storage, psu, case, cooler
            $table->unsignedInteger('quantity')->default(1);
            $table->unsignedBigInteger('unit_price_piastres')->default(0);
            $table->timestamps();

            $table->index(['saved_build_id', 'slot_key']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('saved_build_items');
        Schema::dropIfExists('saved_builds');
    }
};

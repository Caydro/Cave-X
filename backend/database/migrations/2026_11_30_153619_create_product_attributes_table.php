<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('product_attributes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('product_id')->constrained('products')->cascadeOnDelete();
            $table->string('attribute_key', 80);    // socket, tdp_watts, length_mm, ram_type
            $table->string('attribute_value', 255); // AM5, 170, 304, DDR5
            $table->string('attribute_unit', 30)->nullable();
            $table->boolean('is_filterable')->default(true);
            $table->timestamps();

            $table->index(['product_id', 'attribute_key']);
            $table->index(['attribute_key', 'attribute_value', 'is_filterable'], 'attr_key_val_filterable_idx');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('product_attributes');
    }
};

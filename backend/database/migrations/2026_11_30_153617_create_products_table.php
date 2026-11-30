<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('products', function (Blueprint $table) {
            $table->id();
            $table->uuid('uuid')->unique();
            $table->foreignId('category_id')->constrained('categories')->restrictOnDelete();
            $table->foreignId('brand_id')->constrained('brands')->restrictOnDelete();
            $table->string('slug', 150)->unique();
            $table->string('sku', 60)->unique();
            $table->string('barcode', 60)->nullable()->index();
            $table->string('name_en', 200);
            $table->string('name_ar', 200);
            $table->longText('description_en')->nullable();
            $table->longText('description_ar')->nullable();
            $table->unsignedBigInteger('base_price_piastres'); // stored in minor units (Piastres)
            $table->unsignedBigInteger('sale_price_piastres')->nullable();
            $table->unsignedBigInteger('cost_price_piastres')->nullable();
            $table->boolean('is_active')->default(true);
            $table->boolean('is_featured')->default(false);
            $table->boolean('is_cave_original')->default(false);
            $table->unsignedInteger('warranty_months')->default(12);
            $table->boolean('returnable')->default(true);
            $table->unsignedBigInteger('view_count')->default(0);
            $table->timestamps();
            $table->softDeletes();

            $table->index(['category_id', 'is_active', 'base_price_piastres'], 'products_cat_active_price_idx');
            $table->index(['brand_id', 'is_active']);
            $table->index(['is_featured', 'is_active']);
            $table->index(['is_cave_original', 'is_active']);

            if (DB::getDriverName() !== 'sqlite') {
                $table->fullText(['name_en', 'name_ar', 'sku'], 'ft_products_search');
            }
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('products');
    }
};

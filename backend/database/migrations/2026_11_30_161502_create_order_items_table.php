<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('order_items', function (Blueprint $table) {
            $table->id();
            $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
            $table->foreignId('product_id')->constrained('products')->restrictOnDelete();
            $table->foreignId('variant_id')->nullable()->constrained('product_variants')->restrictOnDelete();
            $table->string('snapshot_product_name', 200);
            $table->string('snapshot_sku', 60);
            $table->string('snapshot_image_url', 255)->nullable();
            $table->unsignedBigInteger('unit_price_piastres');
            $table->decimal('tax_rate_percent', 5, 2)->default(14.00);
            $table->unsignedInteger('quantity')->default(1);
            $table->unsignedBigInteger('total_piastres');
            $table->timestamps();

            $table->index('order_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('order_items');
    }
};

<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('orders', function (Blueprint $table) {
            $table->id();
            $table->uuid('uuid')->unique();
            $table->string('order_number', 30)->unique();
            $table->foreignId('user_id')->constrained('users')->restrictOnDelete();
            $table->foreignId('address_id')->constrained('addresses')->restrictOnDelete();
            $table->string('status', 40)->default('pending_payment');
            $table->string('payment_status', 40)->default('unpaid');
            $table->string('delivery_method', 30)->default('standard');
            $table->unsignedBigInteger('subtotal_piastres');
            $table->unsignedBigInteger('tax_piastres');
            $table->unsignedBigInteger('shipping_fee_piastres')->default(0);
            $table->unsignedBigInteger('discount_piastres')->default(0);
            $table->unsignedBigInteger('total_piastres');
            $table->char('currency', 3)->default('EGP');
            $table->string('idempotency_key', 100)->nullable()->unique();
            $table->text('notes')->nullable();
            $table->timestamp('paid_at')->nullable();
            $table->timestamp('packed_at')->nullable();
            $table->timestamp('shipped_at')->nullable();
            $table->timestamp('delivered_at')->nullable();
            $table->timestamp('cancelled_at')->nullable();
            $table->timestamps();
            $table->softDeletes();

            $table->index(['user_id', 'status']);
            $table->index('created_at');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('orders');
    }
};

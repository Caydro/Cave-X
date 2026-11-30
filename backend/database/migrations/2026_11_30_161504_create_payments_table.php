<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('payments', function (Blueprint $table) {
            $table->id();
            $table->uuid('uuid')->unique();
            $table->foreignId('order_id')->constrained('orders')->restrictOnDelete();
            $table->string('gateway', 50); // e.g. paymob, fawry, cod
            $table->string('transaction_id', 150)->nullable()->index();
            $table->string('payment_method', 50); // card, wallet, cod, valu
            $table->unsignedBigInteger('amount_piastres');
            $table->char('currency', 3)->default('EGP');
            $table->string('status', 40)->default('initiated');
            $table->json('raw_payload')->nullable();
            $table->text('error_message')->nullable();
            $table->timestamps();

            $table->index('order_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('payments');
    }
};

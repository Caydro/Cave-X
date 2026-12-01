<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('nexus_deals', function (Blueprint $table) {
            $table->id();
            $table->foreignId('listing_id')->constrained('nexus_listings')->cascadeOnDelete();
            $table->foreignId('buyer_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('seller_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('offer_id')->nullable()->constrained('nexus_offers')->nullOnDelete();
            $table->decimal('agreed_price', 12, 2);
            $table->string('status', 30)->default('offer_accepted')->index();
            $table->string('handshake_code_hash')->nullable();
            $table->timestamp('handshake_expires_at')->nullable();
            $table->unsignedTinyInteger('handshake_attempts')->default(0);
            $table->timestamp('completed_at')->nullable();
            $table->foreignId('cancelled_by')->nullable()->constrained('users')->nullOnDelete();
            $table->string('cancel_reason', 500)->nullable();
            $table->timestamps();

            $table->index(['listing_id', 'status']);
            $table->index(['buyer_id', 'status']);
            $table->index(['seller_id', 'status']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('nexus_deals');
    }
};

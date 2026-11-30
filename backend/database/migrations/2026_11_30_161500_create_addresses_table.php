<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('addresses', function (Blueprint $table) {
            $table->id();
            $table->uuid('uuid')->unique();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('recipient_name', 150);
            $table->string('phone', 25);
            $table->string('street_address', 255);
            $table->string('building_no', 50)->nullable();
            $table->string('floor_no', 20)->nullable();
            $table->string('apartment_no', 20)->nullable();
            $table->string('city', 100);
            $table->string('state_governorate', 100); // e.g. Cairo, Giza, Alexandria
            $table->string('postal_code', 20)->nullable();
            $table->boolean('is_default')->default(false);
            $table->timestamps();

            $table->index('user_id');
            $table->index(['user_id', 'is_default']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('addresses');
    }
};

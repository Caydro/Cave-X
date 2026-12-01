<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('nexus_meetups', function (Blueprint $table) {
            $table->id();
            $table->foreignId('deal_id')->constrained('nexus_deals')->cascadeOnDelete();
            $table->foreignId('proposed_by')->constrained('users')->cascadeOnDelete();
            $table->foreignId('safe_spot_id')->nullable()->constrained('safe_meetup_spots')->nullOnDelete();
            $table->string('place_name');
            $table->string('address', 500);
            $table->decimal('lat', 10, 7);
            $table->decimal('lng', 10, 7);
            $table->timestamp('scheduled_at');
            $table->string('note', 500)->nullable();
            $table->string('status', 30)->default('proposed')->index();
            $table->timestamp('buyer_arrived_at')->nullable();
            $table->timestamp('seller_arrived_at')->nullable();
            $table->timestamps();

            $table->index(['deal_id', 'status']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('nexus_meetups');
    }
};

<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('nexus_reviews', function (Blueprint $table) {
            $table->id();
            $table->foreignId('deal_id')->constrained('nexus_deals')->cascadeOnDelete();
            $table->foreignId('reviewer_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('reviewee_id')->constrained('users')->cascadeOnDelete();
            $table->unsignedTinyInteger('rating');
            $table->text('comment')->nullable();
            $table->json('tags')->nullable();
            $table->timestamp('published_at')->nullable();
            $table->timestamps();

            $table->unique(['deal_id', 'reviewer_id']);
            $table->index(['reviewee_id', 'published_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('nexus_reviews');
    }
};

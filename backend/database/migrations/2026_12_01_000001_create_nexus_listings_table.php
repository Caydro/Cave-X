<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('nexus_listings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('title', 160);
            $table->string('slug', 190)->unique();
            $table->text('description');
            $table->string('category', 40)->index();
            $table->string('condition', 30)->index();
            $table->string('status', 30)->default('active')->index();
            $table->decimal('price', 12, 2);
            $table->boolean('is_negotiable')->default(true);
            $table->string('city', 80)->nullable()->index();
            $table->string('governorate', 80)->nullable()->index();
            $table->json('specs')->nullable();
            $table->json('images')->nullable();
            $table->unsignedInteger('views_count')->default(0);
            $table->timestamp('sold_at')->nullable();
            $table->timestamps();
            $table->softDeletes();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('nexus_listings');
    }
};

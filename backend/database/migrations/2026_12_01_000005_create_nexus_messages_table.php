<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('nexus_messages', function (Blueprint $table) {
            $table->id();
            $table->foreignId('conversation_id')->constrained('nexus_conversations')->cascadeOnDelete();
            $table->foreignId('sender_id')->constrained('users')->cascadeOnDelete();
            $table->uuid('client_uuid');
            $table->string('type', 30)->default('text')->index();
            $table->text('body')->nullable();
            $table->json('metadata')->nullable();
            $table->json('flags')->nullable();
            $table->timestamp('read_at')->nullable();
            $table->timestamps();

            $table->unique(['conversation_id', 'client_uuid'], 'nexus_messages_conv_client_uuid_unique');
            $table->index(['conversation_id', 'id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('nexus_messages');
    }
};

<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('nexus_offers', function (Blueprint $table) {
            if (! Schema::hasColumn('nexus_offers', 'conversation_id')) {
                $table->foreignId('conversation_id')
                    ->nullable()
                    ->after('buyer_id')
                    ->constrained('nexus_conversations')
                    ->nullOnDelete();
            }

            if (! Schema::hasColumn('nexus_offers', 'parent_offer_id')) {
                $table->foreignId('parent_offer_id')
                    ->nullable()
                    ->after('conversation_id')
                    ->constrained('nexus_offers')
                    ->nullOnDelete();
            }

            if (! Schema::hasColumn('nexus_offers', 'offered_by')) {
                $table->foreignId('offered_by')
                    ->nullable()
                    ->after('parent_offer_id')
                    ->constrained('users')
                    ->nullOnDelete();
            }
        });
    }

    public function down(): void
    {
        Schema::table('nexus_offers', function (Blueprint $table) {
            if (Schema::hasColumn('nexus_offers', 'offered_by')) {
                $table->dropConstrainedForeignId('offered_by');
            }

            if (Schema::hasColumn('nexus_offers', 'parent_offer_id')) {
                $table->dropConstrainedForeignId('parent_offer_id');
            }

            if (Schema::hasColumn('nexus_offers', 'conversation_id')) {
                $table->dropConstrainedForeignId('conversation_id');
            }
        });
    }
};

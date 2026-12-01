<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('nexus_reports', function (Blueprint $table) {
            $table->id();
            $table->foreignId('reporter_id')->constrained('users')->cascadeOnDelete();
            $table->string('reportable_type');
            $table->unsignedBigInteger('reportable_id');
            $table->string('reason', 30);
            $table->text('details')->nullable();
            $table->string('status', 30)->default('pending')->index();
            $table->foreignId('handled_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();

            $table->index(['reportable_type', 'reportable_id']);
            $table->index(['reporter_id', 'reportable_type', 'reportable_id'], 'nexus_reports_reporter_target_idx');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('nexus_reports');
    }
};

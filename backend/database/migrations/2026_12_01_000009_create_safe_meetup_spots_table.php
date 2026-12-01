<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('safe_meetup_spots', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('address', 500);
            $table->decimal('lat', 10, 7);
            $table->decimal('lng', 10, 7);
            $table->string('type', 50)->default('mall')->index();
            $table->json('opening_hours')->nullable();
            $table->boolean('is_active')->default(true)->index();
            $table->timestamps();
        });

        $now = now();

        DB::table('safe_meetup_spots')->insert([
            [
                'name' => 'City Centre Alexandria - Main Food Court',
                'address' => 'Cairo-Alexandria Desert Rd, Moharam Bek, Alexandria',
                'lat' => 31.1671000,
                'lng' => 29.9327000,
                'type' => 'mall',
                'opening_hours' => json_encode(['daily' => '10:00 - 23:00']),
                'is_active' => true,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'name' => 'San Stefano Grand Plaza - Ground Atrium',
                'address' => 'El-Gaish Rd, San Stefano, Alexandria',
                'lat' => 31.2456000,
                'lng' => 29.9669000,
                'type' => 'mall',
                'opening_hours' => json_encode(['daily' => '10:00 - 23:30']),
                'is_active' => true,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'name' => 'Green Plaza Mall - Security Gate 1',
                'address' => '14th of May Bridge Rd, Smouha, Alexandria',
                'lat' => 31.2036000,
                'lng' => 29.9613000,
                'type' => 'mall',
                'opening_hours' => json_encode(['daily' => '10:00 - 23:00']),
                'is_active' => true,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'name' => 'Bibliotheca Alexandrina - Main Plaza',
                'address' => 'El Shatby, Port Said St, Alexandria',
                'lat' => 31.2089000,
                'lng' => 29.9092000,
                'type' => 'public_square',
                'opening_hours' => json_encode(['sun_thu' => '10:00 - 19:00', 'fri_sat' => '12:00 - 19:00']),
                'is_active' => true,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'name' => 'Cairo Festival City Mall - Fountain Area',
                'address' => 'Ring Rd, New Cairo, Cairo',
                'lat' => 30.0297000,
                'lng' => 31.4075000,
                'type' => 'mall',
                'opening_hours' => json_encode(['daily' => '10:00 - 00:00']),
                'is_active' => true,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'name' => 'Citystars Heliopolis - Phase 1 Entrance',
                'address' => 'Omar Ibn El-Khattab St, Nasr City, Cairo',
                'lat' => 30.0729000,
                'lng' => 31.3458000,
                'type' => 'mall',
                'opening_hours' => json_encode(['daily' => '10:00 - 23:30']),
                'is_active' => true,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'name' => 'Mall of Egypt - Central Atrium',
                'address' => 'Al Wahat Rd, 6th of October City, Giza/Cairo',
                'lat' => 29.9721000,
                'lng' => 31.0166000,
                'type' => 'mall',
                'opening_hours' => json_encode(['daily' => '10:00 - 23:30']),
                'is_active' => true,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'name' => 'El-Bostan Computer Mall - Ground Lobby',
                'address' => 'Bab El Louk, Downtown, Cairo',
                'lat' => 30.0448000,
                'lng' => 31.2403000,
                'type' => 'tech_hub',
                'opening_hours' => json_encode(['sat_thu' => '11:00 - 22:00']),
                'is_active' => true,
                'created_at' => $now,
                'updated_at' => $now,
            ],
        ]);
    }

    public function down(): void
    {
        Schema::dropIfExists('safe_meetup_spots');
    }
};

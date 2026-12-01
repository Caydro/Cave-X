<?php

namespace App\Console\Commands;

use Database\Seeders\SyntheticHardwareSeeder;
use Illuminate\Console\Command;

class SeedSyntheticHardwareCommand extends Command
{
    protected $signature = 'hkb:seed-synthetic {--count=100000 : Number of synthetic hardware components to insert}';

    protected $description = 'Seed synthetic hardware_components and cpu_specs/gpu_specs in memory-safe 1000-row chunks';

    public function handle(SyntheticHardwareSeeder $seeder): int
    {
        $count = (int) $this->option('count');
        if ($count < 1) {
            $this->error('The --count option must be a positive integer.');

            return self::FAILURE;
        }

        $startTime = microtime(true);
        $this->info("Seeding {$count} synthetic hardware components in chunks of ".SyntheticHardwareSeeder::CHUNK_SIZE.'...');

        $bar = $this->output->createProgressBar($count);
        $bar->start();

        $lastReported = 0;
        $inserted = $seeder->seedCount($count, function (int $current) use ($bar, &$lastReported): void {
            $delta = $current - $lastReported;
            if ($delta > 0) {
                $bar->advance($delta);
                $lastReported = $current;
            }
        });

        $bar->finish();
        $this->newLine();

        $elapsed = round(microtime(true) - $startTime, 2);
        $peakMb = round(memory_get_peak_usage(true) / 1048576, 2);
        $this->info("Seeded {$inserted} synthetic components in {$elapsed}s (peak memory: {$peakMb} MB).");

        return self::SUCCESS;
    }
}

<?php

namespace App\Console\Commands;

use App\Modules\Scoring\Services\ComponentScoringService;
use Illuminate\Console\Command;

class RecalculateHardwareScoresCommand extends Command
{
    protected $signature = 'hkb:recalculate-scores
                            {--scoring-version= : Target scoring version (defaults to config hkb.scoring_version)}
                            {--type= : Optional component type code (cpu, gpu, ram, storage)}';

    protected $description = 'Recalculate derived hardware component scores and sync headline_score to list_summary_json.';

    public function handle(ComponentScoringService $scoringService): int
    {
        $versionOption = $this->option('scoring-version');
        $scoringVersion = $versionOption !== null && $versionOption !== ''
            ? (int) $versionOption
            : (int) config('hkb.scoring_version', 1);

        if ($scoringVersion < 1) {
            $this->error('Invalid --scoring-version. Must be >= 1.');

            return self::FAILURE;
        }

        $typeOption = $this->option('type');
        $typeCode = is_string($typeOption) && trim($typeOption) !== '' ? strtolower(trim($typeOption)) : null;

        if ($typeCode !== null && ! in_array($typeCode, ComponentScoringService::SCORED_TYPES, true)) {
            $this->error(sprintf(
                'Unsupported --type "%s". Allowed: %s.',
                $typeCode,
                implode(', ', ComponentScoringService::SCORED_TYPES)
            ));

            return self::FAILURE;
        }

        $this->info(sprintf(
            'Recalculating hardware scores (scoring_version=%d, type=%s)...',
            $scoringVersion,
            $typeCode ?? 'all'
        ));

        $summary = $scoringService->recalculateAll($scoringVersion, $typeCode);

        $this->info(sprintf(
            'Done: processed %d components, wrote %d scores (scoring_version=%d).',
            $summary['processed'],
            $summary['scores_written'],
            $summary['scoring_version']
        ));

        return self::SUCCESS;
    }
}

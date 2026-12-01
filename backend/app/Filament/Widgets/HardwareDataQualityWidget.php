<?php

namespace App\Filament\Widgets;

use App\Modules\HardwareCatalog\Models\HardwareComponent;
use Filament\Widgets\StatsOverviewWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;

class HardwareDataQualityWidget extends StatsOverviewWidget
{
    protected ?string $heading = 'HKB Data Quality';

    protected function getStats(): array
    {
        $summary = HardwareComponent::query()
            ->selectRaw("
                COUNT(*) as total_count,
                SUM(CASE WHEN data_status = 'verified' THEN 1 ELSE 0 END) as verified_count,
                SUM(CASE WHEN data_status = 'needs_review' THEN 1 ELSE 0 END) as needs_review_count,
                AVG(completeness_score) as avg_completeness
            ")
            ->first();

        $total = (int) ($summary->total_count ?? 0);
        $verified = (int) ($summary->verified_count ?? 0);
        $needsReview = (int) ($summary->needs_review_count ?? 0);
        $avgCompleteness = round((float) ($summary->avg_completeness ?? 0), 1);

        return [
            Stat::make('Total HKB Components', number_format($total))
                ->description('All cataloged hardware items')
                ->color('primary'),
            Stat::make('Verified Components', number_format($verified))
                ->description($needsReview > 0 ? "{$needsReview} needs review" : 'All reviewed items verified')
                ->color('success'),
            Stat::make('Needs Review', number_format($needsReview))
                ->description('Components flagged for verification')
                ->color($needsReview > 0 ? 'warning' : 'gray'),
            Stat::make('Avg Completeness Score', $avgCompleteness.'%')
                ->description('Metadata & typed spec coverage')
                ->color($avgCompleteness >= 80 ? 'success' : ($avgCompleteness >= 50 ? 'warning' : 'danger')),
        ];
    }
}

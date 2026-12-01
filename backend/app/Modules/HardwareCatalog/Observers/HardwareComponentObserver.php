<?php

namespace App\Modules\HardwareCatalog\Observers;

use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\TypedSpecModel;
use App\Modules\HardwareCatalog\Services\ListSummaryBuilder;

class HardwareComponentObserver
{
    public function __construct(
        private readonly ListSummaryBuilder $listSummaryBuilder,
    ) {}

    public function saving(HardwareComponent $component): void
    {
        if ($component->release_year === null && $component->release_date !== null) {
            $component->release_year = (int) $component->release_date->format('Y');
        }

        $summary = $this->listSummaryBuilder->build($component);
        $component->completeness_score = $summary['completeness_score'];
        $component->list_summary_json = $summary['list_summary_json'];
    }

    public function saved(HardwareComponent $component): void
    {
        $typeCode = $component->resolveTypeCode();
        if (! $typeCode || ! isset(HardwareComponent::TYPE_SPEC_CLASSES[$typeCode])) {
            return;
        }

        $specClass = HardwareComponent::TYPE_SPEC_CLASSES[$typeCode];
        if (! is_subclass_of($specClass, TypedSpecModel::class)) {
            return;
        }

        $specClass::query()
            ->where('component_id', $component->id)
            ->update([
                'manufacturer_id' => $component->manufacturer_id,
                'release_year' => $component->release_year,
            ]);
    }
}

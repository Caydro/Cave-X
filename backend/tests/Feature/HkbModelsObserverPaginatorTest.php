<?php

namespace Tests\Feature;

use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\CpuSpec;
use App\Modules\HardwareCatalog\Models\DataSource;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\Manufacturer;
use App\Modules\HardwareCatalog\Services\SignedCursorPaginator;
use App\Modules\Reports\Models\BuildReport;
use App\Modules\Reports\Models\UserBuild;
use App\Modules\Reports\Models\UserBuildItem;
use App\Modules\Scoring\Models\ArchitectureFactor;
use App\Modules\Scoring\Models\ComponentScore;
use App\Modules\Suitability\Models\WorkloadProfile;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

class HkbModelsObserverPaginatorTest extends TestCase
{
    use RefreshDatabase;

    public function test_observer_computes_completeness_and_syncs_denormalized_columns(): void
    {
        $amd = Manufacturer::create([
            'name' => 'AMD',
            'slug' => 'amd',
        ]);
        $intel = Manufacturer::create([
            'name' => 'Intel',
            'slug' => 'intel',
        ]);
        $cpuType = ComponentType::create([
            'code' => 'cpu',
            'name_en' => 'Processor',
            'name_ar' => 'معالج',
        ]);
        $source = DataSource::create([
            'name' => 'Manufacturer Spec Sheet',
            'type' => 'manufacturer',
        ]);

        $component = HardwareComponent::create([
            'type_id' => $cpuType->id,
            'manufacturer_id' => $amd->id,
            'family' => 'Ryzen 7',
            'model' => '7800X3D',
            'display_name' => 'AMD Ryzen 7 7800X3D',
            'slug' => 'amd-ryzen-7-7800x3d',
            'architecture' => 'Zen 4',
            'segment' => 'enthusiast',
            'release_year' => 2023,
            'msrp_usd_cents' => 44900,
            'source_id' => $source->id,
        ]);

        $this->assertGreaterThan(0, $component->completeness_score);
        $this->assertIsArray($component->list_summary_json);
        $this->assertArrayHasKey('specs', $component->list_summary_json);
        $this->assertNull($component->list_summary_json['headline_score']);

        CpuSpec::create([
            'component_id' => $component->id,
            'manufacturer_id' => $amd->id,
            'release_year' => 2023,
            'socket' => 'AM5',
            'cores' => 8,
            'threads' => 16,
            'boost_clock_mhz' => 5000,
            'tdp_w' => 120,
        ]);

        ComponentScore::create([
            'component_id' => $component->id,
            'metric_key' => 'gaming',
            'raw_value' => 145.5,
            'normalized_score' => 94.5,
            'confidence' => 'measured',
            'scoring_version' => 1,
            'source_id' => $source->id,
        ]);

        // Updating manufacturer_id & release_year on HardwareComponent should sync to cpu_specs
        // and refresh completeness_score + list_summary_json.
        $component->update([
            'manufacturer_id' => $intel->id,
            'release_year' => 2024,
        ]);

        $spec = CpuSpec::findOrFail($component->id);
        $this->assertSame($intel->id, $spec->manufacturer_id);
        $this->assertSame(2024, $spec->release_year);

        $component->refresh();
        $this->assertSame([
            'socket' => 'AM5',
            'cores' => '8C / 16T',
            'boost_clock_mhz' => 5000,
            'tdp_w' => 120,
        ], $component->list_summary_json['specs']);
        $this->assertSame('gaming', $component->list_summary_json['headline_score']['metric_key']);
        $this->assertSame(94.5, $component->list_summary_json['headline_score']['score']);

        // SoftDeletes works on HardwareComponent
        $component->delete();
        $this->assertSoftDeleted('hardware_components', ['id' => $component->id]);
    }

    public function test_scoring_suitability_and_reports_models_persist_cleanly(): void
    {
        $mfr = Manufacturer::create(['name' => 'NVIDIA', 'slug' => 'nvidia']);
        $type = ComponentType::create(['code' => 'gpu', 'name_en' => 'GPU', 'name_ar' => 'كرت شاشة']);
        $component = HardwareComponent::create([
            'type_id' => $type->id,
            'manufacturer_id' => $mfr->id,
            'model' => 'RTX 4070',
            'display_name' => 'NVIDIA GeForce RTX 4070',
            'slug' => 'nvidia-rtx-4070',
        ]);

        ArchitectureFactor::create([
            'type_code' => 'gpu',
            'architecture' => 'Ada Lovelace',
            'ipc_or_efficiency_factor' => 1.25,
        ]);

        $workload = WorkloadProfile::create([
            'code' => 'gaming_1440p',
            'name_en' => '1440p Gaming',
            'name_ar' => 'ألعاب 1440p',
        ]);
        $workload->metricWeights()->create([
            'metric_key' => 'gaming',
            'weight' => 0.700,
        ]);

        $build = UserBuild::create([
            'name' => 'My Build',
            'kind' => 'custom_desktop',
        ]);
        UserBuildItem::create([
            'build_id' => $build->id,
            'slot' => 'gpu',
            'component_id' => $component->id,
            'quantity' => 1,
        ]);
        $report = BuildReport::create([
            'build_id' => $build->id,
            'build_hash' => str_repeat('a', 64),
            'scoring_version' => 1,
            'ruleset_version' => 1,
            'locale' => 'en',
            'report_json' => ['score' => 88],
            'generated_at' => now(),
        ]);

        $this->assertSame(1, $build->items()->count());
        $this->assertSame($build->id, $report->build->id);
    }

    public function test_signed_cursor_paginator_keyset_pagination_and_tamper_detection(): void
    {
        $mfr = Manufacturer::create(['name' => 'Corsair', 'slug' => 'corsair']);
        $type = ComponentType::create(['code' => 'ram', 'name_en' => 'RAM', 'name_ar' => 'ذاكرة']);

        for ($i = 1; $i <= 5; $i++) {
            HardwareComponent::create([
                'type_id' => $type->id,
                'manufacturer_id' => $mfr->id,
                'model' => "Vengeance {$i}",
                'display_name' => "Corsair Vengeance {$i}",
                'slug' => "corsair-vengeance-{$i}",
                'release_year' => 2020 + ($i % 2),
            ]);
        }

        $paginator = app(SignedCursorPaginator::class);

        // Verify no COUNT(*) query is executed and max limit is clamped to 50
        DB::enableQueryLog();
        $page1 = $paginator->paginate(
            HardwareComponent::query(),
            cursor: null,
            limit: 2,
            sortColumn: 'release_year',
            sortDirection: 'desc',
        );
        $queries = DB::getQueryLog();
        DB::disableQueryLog();

        foreach ($queries as $q) {
            $this->assertStringNotContainsStringIgnoringCase('count(*)', $q['query']);
        }

        $this->assertCount(2, $page1['items']);
        $this->assertTrue($page1['meta']['has_more']);
        $this->assertNull($page1['meta']['prev_cursor']);
        $this->assertNotNull($page1['meta']['next_cursor']);
        $this->assertSame(2, $page1['meta']['limit']);

        // Page 2
        $page2 = $paginator->paginate(
            HardwareComponent::query(),
            cursor: $page1['meta']['next_cursor'],
            limit: 2,
            sortColumn: 'release_year',
            sortDirection: 'desc',
        );
        $this->assertCount(2, $page2['items']);
        $this->assertTrue($page2['meta']['has_more']);
        $this->assertNotNull($page2['meta']['prev_cursor']);

        // Ensure no overlap between page 1 and page 2
        $page1Ids = $page1['items']->pluck('id')->all();
        $page2Ids = $page2['items']->pluck('id')->all();
        $this->assertEmpty(array_intersect($page1Ids, $page2Ids));

        // Page 3 (final item)
        $page3 = $paginator->paginate(
            HardwareComponent::query(),
            cursor: $page2['meta']['next_cursor'],
            limit: 2,
            sortColumn: 'release_year',
            sortDirection: 'desc',
        );
        $this->assertCount(1, $page3['items']);
        $this->assertFalse($page3['meta']['has_more']);
        $this->assertNull($page3['meta']['next_cursor']);

        // Max limit clamped to 50
        $clamped = $paginator->paginate(HardwareComponent::query(), limit: 200);
        $this->assertSame(50, $clamped['meta']['limit']);

        // Tampered cursor throws ValidationException (422)
        $tampered = $page1['meta']['next_cursor'].'tampered';
        try {
            $paginator->paginate(HardwareComponent::query(), cursor: $tampered);
            $this->fail('Expected ValidationException for tampered cursor');
        } catch (ValidationException $e) {
            $this->assertSame(422, $e->status);
        }
    }
}

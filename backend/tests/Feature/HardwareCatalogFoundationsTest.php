<?php

namespace Tests\Feature;

use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\CpuSpec;
use App\Modules\HardwareCatalog\Models\DataSource;
use App\Modules\HardwareCatalog\Models\GpuSpec;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\Manufacturer;
use App\Modules\HardwareCatalog\Services\SignedCursorPaginator;
use App\Modules\Scoring\Models\ArchitectureFactor;
use App\Modules\Suitability\Models\WorkloadProfile;
use Database\Seeders\HardwareBaseSeeder;
use Database\Seeders\SyntheticHardwareSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

class HardwareCatalogFoundationsTest extends TestCase
{
    use RefreshDatabase;

    public function test_hardware_base_seeder_is_idempotent_and_populates_expected_counts(): void
    {
        $this->seed(HardwareBaseSeeder::class);
        $this->seed(HardwareBaseSeeder::class);

        $this->assertSame(11, ComponentType::count());
        $this->assertSame(14, Manufacturer::count());
        $this->assertSame(2, DataSource::count());
        $this->assertSame(37, ArchitectureFactor::count());
        $this->assertSame(17, WorkloadProfile::count());
        $this->assertSame(12, WorkloadProfile::where('is_core_mvp', true)->count());
        $this->assertSame(5, WorkloadProfile::where('is_core_mvp', false)->count());

        $expectedTypes = ['cpu', 'gpu', 'motherboard', 'ram', 'storage', 'psu', 'case', 'cooler', 'monitor', 'laptop', 'prebuilt'];
        foreach ($expectedTypes as $code) {
            $type = ComponentType::where('code', $code)->first();
            $this->assertNotNull($type, "Missing component type: {$code}");
            $this->assertNotEmpty($type->name_en);
            $this->assertNotEmpty($type->name_ar);
        }

        $workloads = WorkloadProfile::all();
        foreach ($workloads as $workload) {
            $this->assertNotEmpty($workload->name_en);
            $this->assertNotEmpty($workload->name_ar);
        }
    }

    public function test_synthetic_seeder_and_signed_cursor_paginator_traverse_without_duplicates_and_reject_tamper(): void
    {
        $this->seed(HardwareBaseSeeder::class);

        $this->artisan('hkb:seed-synthetic', ['--count' => 500])
            ->assertSuccessful();

        $this->assertSame(500, HardwareComponent::count());
        $this->assertSame(500, CpuSpec::count() + GpuSpec::count());

        $sample = HardwareComponent::first();
        $this->assertNotNull($sample);
        $this->assertIsArray($sample->list_summary_json);
        $this->assertArrayHasKey('specs', $sample->list_summary_json);
        $this->assertArrayHasKey('headline_score', $sample->list_summary_json);

        $paginator = app(SignedCursorPaginator::class);
        $collectedIds = [];
        $cursor = null;
        $pages = 0;

        do {
            $result = $paginator->paginate(
                HardwareComponent::query(),
                cursor: $cursor,
                limit: 50,
                sortColumn: 'release_year',
                sortDirection: 'desc',
            );

            foreach ($result['items'] as $item) {
                $collectedIds[] = $item->id;
            }

            $cursor = $result['meta']['next_cursor'];
            $pages++;
        } while ($result['meta']['has_more']);

        $this->assertSame(10, $pages);
        $this->assertCount(500, $collectedIds);
        $this->assertCount(500, array_unique($collectedIds));
        $this->assertNull($cursor);

        // Tampered cursor must throw ValidationException (HTTP 422)
        $firstPage = $paginator->paginate(HardwareComponent::query(), limit: 20);
        $tamperedCursor = $firstPage['meta']['next_cursor'].'x';

        try {
            $paginator->paginate(HardwareComponent::query(), cursor: $tamperedCursor);
            $this->fail('Expected ValidationException for tampered cursor.');
        } catch (ValidationException $e) {
            $this->assertSame(422, $e->status);
        }
    }

    public function test_synthetic_seeder_handles_multi_chunk_batches(): void
    {
        $this->seed(HardwareBaseSeeder::class);

        $seeder = app(SyntheticHardwareSeeder::class);
        $inserted = $seeder->seedCount(1200);

        $this->assertSame(1200, $inserted);
        $this->assertSame(1200, HardwareComponent::count());
        $this->assertSame(1200, CpuSpec::count() + GpuSpec::count());
    }

    public function test_zero_join_list_query_uses_at_most_two_queries_and_zero_n_plus_one(): void
    {
        $this->seed(HardwareBaseSeeder::class);
        app(SyntheticHardwareSeeder::class)->seedCount(500);

        $paginator = app(SignedCursorPaginator::class);

        DB::flushQueryLog();
        DB::enableQueryLog();

        $page = $paginator->paginate(
            HardwareComponent::query()->select([
                'id',
                'type_id',
                'manufacturer_id',
                'display_name',
                'slug',
                'release_year',
                'list_summary_json',
                'completeness_score',
            ]),
            limit: 50,
            sortColumn: 'release_year',
            sortDirection: 'desc',
        );

        $rendered = $page['items']->map(fn (HardwareComponent $item): array => [
            'id' => $item->id,
            'display_name' => $item->display_name,
            'specs' => $item->list_summary_json['specs'] ?? [],
            'headline_score' => $item->list_summary_json['headline_score'] ?? null,
        ])->all();

        $queries = DB::getQueryLog();
        DB::disableQueryLog();

        $this->assertCount(50, $rendered);
        $this->assertLessThanOrEqual(2, count($queries));

        foreach ($queries as $query) {
            $this->assertStringNotContainsStringIgnoringCase('join ', $query['query']);
            $this->assertStringNotContainsStringIgnoringCase('count(*)', $query['query']);
        }
    }
}

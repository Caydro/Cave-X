<?php

namespace Tests\Feature;

use App\Models\Brand;
use App\Models\Category;
use App\Models\Inventory;
use App\Models\Product;
use App\Modules\HardwareCatalog\Models\ComponentAlias;
use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\CpuSpec;
use App\Modules\HardwareCatalog\Models\DataSource;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\Manufacturer;
use App\Modules\HardwareCatalog\Models\StoreProductHardwareLink;
use App\Modules\Scoring\Models\ComponentScore;
use Database\Seeders\HardwareBaseSeeder;
use Database\Seeders\SyntheticHardwareSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class HardwareExplorerApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        $this->seed(HardwareBaseSeeder::class);
    }

    public function test_types_endpoint_returns_seeded_types_with_counts(): void
    {
        app(SyntheticHardwareSeeder::class)->seedCount(10);

        $response = $this->getJson('/api/v1/hardware/types');

        $response->assertOk()
            ->assertJsonPath('success', true);

        $types = collect($response->json('data'));
        $this->assertCount(11, $types);

        $cpu = $types->firstWhere('code', 'cpu');
        $gpu = $types->firstWhere('code', 'gpu');
        $this->assertNotNull($cpu);
        $this->assertNotNull($gpu);
        $this->assertSame(5, $cpu['count']);
        $this->assertSame(5, $gpu['count']);
    }

    public function test_list_by_type_uses_zero_join_and_at_most_two_queries(): void
    {
        app(SyntheticHardwareSeeder::class)->seedCount(60);

        // Warm type cache is optional; even cold it must be <= 2 queries
        DB::flushQueryLog();
        DB::enableQueryLog();

        $response = $this->getJson('/api/v1/hardware/cpu?limit=20');

        $queries = DB::getQueryLog();
        DB::disableQueryLog();

        $response->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(20, 'data')
            ->assertJsonPath('meta.has_more', true)
            ->assertJsonPath('meta.limit', 20);

        $this->assertLessThanOrEqual(2, count($queries));

        foreach ($queries as $query) {
            $this->assertStringNotContainsStringIgnoringCase('join ', $query['query']);
            $this->assertStringNotContainsStringIgnoringCase('count(*)', $query['query']);
        }
    }

    public function test_list_by_type_cursor_pagination_and_tampered_cursor_returns_422(): void
    {
        app(SyntheticHardwareSeeder::class)->seedCount(50);

        $collectedIds = [];
        $cursor = null;

        do {
            $url = '/api/v1/hardware/cpu?limit=10'.($cursor ? '&cursor='.urlencode($cursor) : '');
            $response = $this->getJson($url)->assertOk();

            foreach ($response->json('data') as $item) {
                $collectedIds[] = $item['id'];
            }

            $cursor = $response->json('meta.next_cursor');
        } while ($response->json('meta.has_more'));

        $this->assertCount(25, $collectedIds);
        $this->assertCount(25, array_unique($collectedIds));

        $firstPage = $this->getJson('/api/v1/hardware/cpu?limit=10')->assertOk();
        $tampered = $firstPage->json('meta.next_cursor').'tampered';

        $this->getJson('/api/v1/hardware/cpu?cursor='.urlencode($tampered))
            ->assertStatus(422)
            ->assertJsonValidationErrors(['cursor']);
    }

    public function test_list_by_type_supports_typed_spec_filters(): void
    {
        $cpuTypeId = (int) ComponentType::where('code', 'cpu')->value('id');
        $amdId = (int) Manufacturer::where('slug', 'amd')->value('id');
        $intelId = (int) Manufacturer::where('slug', 'intel')->value('id');

        $ryzen = HardwareComponent::create([
            'type_id' => $cpuTypeId,
            'manufacturer_id' => $amdId,
            'family' => 'Ryzen 7',
            'model' => '7800X3D',
            'display_name' => 'AMD Ryzen 7 7800X3D',
            'slug' => 'amd-ryzen-7-7800x3d',
            'segment' => 'enthusiast',
            'release_year' => 2023,
            'data_status' => 'verified',
        ]);
        CpuSpec::create([
            'component_id' => $ryzen->id,
            'manufacturer_id' => $amdId,
            'release_year' => 2023,
            'socket' => 'AM5',
            'cores' => 8,
            'threads' => 16,
            'tdp_w' => 120,
        ]);

        $core = HardwareComponent::create([
            'type_id' => $cpuTypeId,
            'manufacturer_id' => $intelId,
            'family' => 'Core i5',
            'model' => '14600K',
            'display_name' => 'Intel Core i5-14600K',
            'slug' => 'intel-core-i5-14600k',
            'segment' => 'performance',
            'release_year' => 2023,
            'data_status' => 'verified',
        ]);
        CpuSpec::create([
            'component_id' => $core->id,
            'manufacturer_id' => $intelId,
            'release_year' => 2023,
            'socket' => 'LGA1700',
            'cores' => 14,
            'threads' => 20,
            'tdp_w' => 125,
        ]);

        $response = $this->getJson("/api/v1/hardware/cpu?manufacturer_id={$amdId}&release_year=2023&specs[socket]=AM5&specs[cores_min]=8");

        $response->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.slug', 'amd-ryzen-7-7800x3d');
    }

    public function test_detail_by_slug_returns_specs_scores_lineage_similar_and_store_link(): void
    {
        $cpuTypeId = (int) ComponentType::where('code', 'cpu')->value('id');
        $amdId = (int) Manufacturer::where('slug', 'amd')->value('id');
        $sourceId = (int) DataSource::first()->id;

        $prev = HardwareComponent::create([
            'type_id' => $cpuTypeId,
            'manufacturer_id' => $amdId,
            'family' => 'Ryzen 7',
            'model' => '5800X3D',
            'display_name' => 'AMD Ryzen 7 5800X3D',
            'slug' => 'amd-ryzen-7-5800x3d',
            'segment' => 'enthusiast',
            'release_year' => 2022,
            'data_status' => 'verified',
            'source_id' => $sourceId,
        ]);

        $next = HardwareComponent::create([
            'type_id' => $cpuTypeId,
            'manufacturer_id' => $amdId,
            'family' => 'Ryzen 7',
            'model' => '9800X3D',
            'display_name' => 'AMD Ryzen 7 9800X3D',
            'slug' => 'amd-ryzen-7-9800x3d',
            'segment' => 'enthusiast',
            'release_year' => 2024,
            'data_status' => 'verified',
            'source_id' => $sourceId,
        ]);

        $target = HardwareComponent::create([
            'type_id' => $cpuTypeId,
            'manufacturer_id' => $amdId,
            'family' => 'Ryzen 7',
            'model' => '7800X3D',
            'display_name' => 'AMD Ryzen 7 7800X3D',
            'slug' => 'amd-ryzen-7-7800x3d',
            'segment' => 'enthusiast',
            'release_year' => 2023,
            'predecessor_id' => $prev->id,
            'successor_id' => $next->id,
            'data_status' => 'verified',
            'source_id' => $sourceId,
        ]);

        CpuSpec::create([
            'component_id' => $target->id,
            'manufacturer_id' => $amdId,
            'release_year' => 2023,
            'socket' => 'AM5',
            'cores' => 8,
            'threads' => 16,
            'boost_clock_mhz' => 5000,
            'tdp_w' => 120,
        ]);

        ComponentScore::create([
            'component_id' => $target->id,
            'metric_key' => 'gaming',
            'raw_value' => 1850.0,
            'normalized_score' => 94.5,
            'confidence' => 'measured',
            'scoring_version' => 1,
            'source_id' => $sourceId,
        ]);

        ComponentAlias::create([
            'component_id' => $target->id,
            'alias' => 'R7 7800X3D',
        ]);

        $category = Category::create([
            'slug' => 'processors',
            'name_en' => 'Processors',
            'name_ar' => 'المعالجات',
            'is_active' => true,
        ]);
        $brand = Brand::create([
            'slug' => 'amd-store',
            'name' => 'AMD',
            'is_active' => true,
        ]);
        $product = Product::create([
            'category_id' => $category->id,
            'brand_id' => $brand->id,
            'slug' => 'amd-ryzen-7-7800x3d-box',
            'sku' => 'CPU-7800X3D',
            'name_en' => 'AMD Ryzen 7 7800X3D Box',
            'name_ar' => 'معالج AMD Ryzen 7 7800X3D',
            'base_price_piastres' => 2100000,
            'sale_price_piastres' => 1950000,
            'is_active' => true,
        ]);
        Inventory::create([
            'product_id' => $product->id,
            'quantity_on_hand' => 12,
            'quantity_reserved' => 2,
            'safety_stock_threshold' => 3,
        ]);
        StoreProductHardwareLink::create([
            'store_product_id' => $product->id,
            'hardware_component_id' => $target->id,
            'is_primary' => true,
        ]);

        $response = $this->getJson('/api/v1/hardware/cpu/amd-ryzen-7-7800x3d');

        $response->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.slug', 'amd-ryzen-7-7800x3d')
            ->assertJsonPath('data.specs.socket', 'AM5')
            ->assertJsonPath('data.specs.cores', 8)
            ->assertJsonPath('data.scores.0.metric_key', 'gaming')
            ->assertJsonPath('data.scores.0.confidence', 'measured')
            ->assertJsonPath('data.predecessor.slug', 'amd-ryzen-7-5800x3d')
            ->assertJsonPath('data.successor.slug', 'amd-ryzen-7-9800x3d')
            ->assertJsonPath('data.aliases.0', 'R7 7800X3D')
            ->assertJsonPath('data.store_links.0.product.slug', 'amd-ryzen-7-7800x3d-box')
            ->assertJsonPath('data.store_links.0.product.effective_price_piastres', 1950000)
            ->assertJsonPath('data.store_links.0.product.in_stock', true)
            ->assertJsonPath('data.store_links.0.product.available_stock', 10);

        $this->assertGreaterThanOrEqual(1, count($response->json('data.similar')));

        // Similar endpoint
        $this->getJson("/api/v1/hardware/{$target->id}/similar?limit=5")
            ->assertOk()
            ->assertJsonPath('success', true);
    }

    public function test_facets_and_search_hardware_endpoints(): void
    {
        $cpuTypeId = (int) ComponentType::where('code', 'cpu')->value('id');
        $amdId = (int) Manufacturer::where('slug', 'amd')->value('id');

        $ryzen = HardwareComponent::create([
            'type_id' => $cpuTypeId,
            'manufacturer_id' => $amdId,
            'family' => 'Ryzen 9',
            'model' => '7950X',
            'display_name' => 'AMD Ryzen 9 7950X',
            'slug' => 'amd-ryzen-9-7950x',
            'segment' => 'enthusiast',
            'release_year' => 2022,
            'data_status' => 'verified',
        ]);
        CpuSpec::create([
            'component_id' => $ryzen->id,
            'manufacturer_id' => $amdId,
            'release_year' => 2022,
            'socket' => 'AM5',
            'cores' => 16,
        ]);
        ComponentAlias::create([
            'component_id' => $ryzen->id,
            'alias' => 'Raphael Flagship 16C',
        ]);

        // Facets endpoint
        $this->getJson('/api/v1/hardware/facets/cpu')
            ->assertOk()
            ->assertJsonPath('data.type.code', 'cpu')
            ->assertJsonPath('data.manufacturers.0.slug', 'amd')
            ->assertJsonPath('data.years.0', 2022)
            ->assertJsonPath('data.spec_facets.socket.0', 'AM5');

        $this->getJson('/api/v1/hardware/facets/nonexistent')
            ->assertStatus(404);

        // Search by display_name
        $this->getJson('/api/v1/search/hardware?q=7950X&type=cpu')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.slug', 'amd-ryzen-9-7950x');

        // Search by alias
        $this->getJson('/api/v1/search/hardware?q=Raphael+Flagship')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.slug', 'amd-ryzen-9-7950x');
    }
}

<?php

namespace Tests\Feature;

use App\Models\User;
use App\Modules\HardwareCatalog\Contracts\HardwareSearchInterface;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\LaptopConfiguration;
use App\Modules\HardwareCatalog\Search\MeilisearchDriver;
use App\Modules\Reports\Models\UserBuild;
use App\Modules\Suitability\Models\SoftwareTitle;
use Database\Seeders\HardwareBaseSeeder;
use Database\Seeders\LaptopAndSoftwareSeeder;
use Database\Seeders\WorkloadRulesSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;
use Tests\TestCase;

class HardwarePhase2ExpansionTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(HardwareBaseSeeder::class);
        $this->seed(WorkloadRulesSeeder::class);
        $this->seed(LaptopAndSoftwareSeeder::class);
    }

    public function test_laptops_index_supports_filters_and_cursor_pagination(): void
    {
        $page1 = $this->getJson('/api/v1/laptops?limit=3');
        $page1->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(3, 'data')
            ->assertJsonPath('meta.has_more', true);

        $cursor = $page1->json('meta.next_cursor');
        $this->assertNotEmpty($cursor);

        $page2 = $this->getJson('/api/v1/laptops?limit=3&cursor='.urlencode((string) $cursor));
        $page2->assertOk()
            ->assertJsonCount(3, 'data');

        $gaming = $this->getJson('/api/v1/laptops?category=gaming&min_refresh_hz=165&ram_gb=32');
        $gaming->assertOk();
        $this->assertGreaterThanOrEqual(2, count($gaming->json('data')));
        foreach ($gaming->json('data') as $item) {
            $this->assertSame('gaming', $item['category']);
            $this->assertGreaterThanOrEqual(165, $item['refresh_hz']);
            $this->assertContains(32, $item['ram_options_gb']);
        }

        $light = $this->getJson('/api/v1/laptops?max_weight_kg=1.3');
        $light->assertOk();
        $this->assertGreaterThanOrEqual(2, count($light->json('data')));
        foreach ($light->json('data') as $item) {
            $this->assertLessThanOrEqual(1.3, $item['weight_kg']);
        }

        $search = $this->getJson('/api/v1/laptops?search=Zephyrus');
        $search->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.slug', 'asus-rog-zephyrus-g16-2024');
    }

    public function test_laptop_show_returns_full_specs_configurations_and_mobile_scores(): void
    {
        $response = $this->getJson('/api/v1/laptops/asus-rog-zephyrus-g16-2024');

        $response->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.slug', 'asus-rog-zephyrus-g16-2024')
            ->assertJsonPath('data.specs.category', 'gaming')
            ->assertJsonStructure([
                'data' => [
                    'id',
                    'slug',
                    'display_name',
                    'specs' => ['screen_size_in', 'resolution', 'refresh_hz', 'panel_type', 'weight_kg', 'battery_wh'],
                    'mobile_scores' => ['overall', 'portability', 'battery', 'battery_est_hours', 'display', 'thermals', 'performance'],
                    'laptop_extras' => ['battery_est', 'portability', 'thermals', 'display_notes'],
                    'laptop_configurations' => [
                        '*' => ['id', 'sku', 'ram_gb', 'storage_gb', 'cpu', 'gpu', 'mobile_scores'],
                    ],
                    'store_links',
                    'primary_store_link',
                ],
            ]);

        $this->getJson('/api/v1/laptops/non-existent-laptop')->assertNotFound();
    }

    public function test_software_catalog_supports_filtering_and_pagination(): void
    {
        $all = $this->getJson('/api/v1/software?limit=5');
        $all->assertOk()
            ->assertJsonCount(5, 'data')
            ->assertJsonPath('meta.has_more', true);

        $games = $this->getJson('/api/v1/software?kind=game&search=Cyberpunk');
        $games->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Cyberpunk 2077')
            ->assertJsonPath('data.0.kind', 'game');
    }

    public function test_can_i_run_evaluates_laptop_configuration_and_desktop_components(): void
    {
        $highEndConfig = LaptopConfiguration::query()->where('sku', 'LEG7I-4090-32G')->firstOrFail();
        $cyberpunk = SoftwareTitle::query()->where('name', 'Cyberpunk 2077')->firstOrFail();
        $valorant = SoftwareTitle::query()->where('name', 'Valorant')->firstOrFail();

        $res = $this->postJson('/api/v1/builder/can-i-run', [
            'laptop_configuration_id' => $highEndConfig->id,
            'software_ids' => [$cyberpunk->id, $valorant->id],
        ]);

        $res->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.hardware_profile.source_type', 'laptop_configuration')
            ->assertJsonPath('data.summary.total_evaluated', 2)
            ->assertJsonStructure([
                'data' => [
                    'hardware_profile' => ['cpu_single', 'cpu_multi', 'gpu_score', 'vram_gb', 'ram_gb', 'storage_gb', 'has_ssd'],
                    'summary' => ['total_evaluated', 'pass_count', 'marginal_count', 'fail_count'],
                    'results' => [
                        '*' => [
                            'software_id',
                            'name',
                            'verdict',
                            'best_playable_tier',
                            'tiers' => [
                                'minimum' => [
                                    'verdict',
                                    'deltas' => ['cpu_single', 'cpu_multi', 'gpu_score', 'vram_gb', 'ram_gb', 'storage_gb'],
                                ],
                            ],
                        ],
                    ],
                ],
            ]);

        // Also test with component_ids (desktop/component list)
        $cpu = HardwareComponent::query()->where('slug', 'intel-core-i9-14900hx')->firstOrFail();
        $gpu = HardwareComponent::query()->where('slug', 'rtx-4090-laptop')->firstOrFail();

        $compRes = $this->postJson('/api/v1/builder/can-i-run', [
            'component_ids' => [$cpu->id, $gpu->id],
            'software_ids' => [$valorant->id],
        ]);
        $compRes->assertOk()
            ->assertJsonPath('data.hardware_profile.source_type', 'build_components');
    }

    public function test_build_report_supports_laptop_configuration_id_and_populates_extras_and_software_checks(): void
    {
        $config = LaptopConfiguration::query()->where('sku', 'GU605-4080-32G')->firstOrFail();

        $res = $this->postJson('/api/v1/builder/report', [
            'laptop_configuration_id' => $config->id,
            'locale' => 'en',
        ]);

        $res->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.meta.laptop_configuration_id', $config->id)
            ->assertJsonStructure([
                'data' => [
                    'laptop_extras' => ['battery_est', 'portability', 'thermals', 'display_notes', 'mobile_scores'],
                    'software_checks' => ['summary', 'items'],
                ],
            ]);
    }

    public function test_branded_report_export_supports_ltr_and_rtl_and_respects_privacy(): void
    {
        $owner = User::factory()->create();
        $other = User::factory()->create();
        $config = LaptopConfiguration::query()->where('sku', 'GU605-4080-32G')->firstOrFail();

        $publicBuild = UserBuild::query()->create([
            'user_id' => $owner->id,
            'name' => 'My Zephyrus G16',
            'kind' => 'laptop',
            'laptop_configuration_id' => $config->id,
            'share_token' => 'pub-'.Str::random(12),
            'is_public' => true,
        ]);

        $enExport = $this->get("/api/v1/builder/reports/{$publicBuild->share_token}/export?locale=en");
        $enExport->assertOk()
            ->assertSee('dir="ltr"', false)
            ->assertSee('CAVE', false)
            ->assertSee('My Zephyrus G16');

        $arExport = $this->get("/api/v1/builder/reports/{$publicBuild->share_token}/export?locale=ar");
        $arExport->assertOk()
            ->assertSee('dir="rtl"', false)
            ->assertSee('lang="ar"', false);

        $privateBuild = UserBuild::query()->create([
            'user_id' => $owner->id,
            'name' => 'Private Build',
            'kind' => 'laptop',
            'laptop_configuration_id' => $config->id,
            'share_token' => 'priv-'.Str::random(12),
            'is_public' => false,
        ]);

        $this->actingAs($other, 'sanctum')
            ->getJson("/api/v1/builder/reports/{$privateBuild->share_token}/export")
            ->assertForbidden();

        $this->actingAs($owner, 'sanctum')
            ->get("/api/v1/builder/reports/{$privateBuild->share_token}/export")
            ->assertOk();
    }

    public function test_meilisearch_driver_wiring_and_http_search(): void
    {
        config()->set('hkb.search_driver', 'meilisearch');
        config()->set('hkb.meilisearch.host', 'http://meili.test:7700');

        $driver = app(HardwareSearchInterface::class);
        $this->assertInstanceOf(MeilisearchDriver::class, $driver);

        $laptop = HardwareComponent::query()->where('slug', 'asus-rog-zephyrus-g16-2024')->firstOrFail();

        Http::fake([
            'http://meili.test:7700/indexes/*/search' => Http::response([
                'hits' => [
                    ['id' => $laptop->id],
                ],
            ], 200),
        ]);

        $res = $this->getJson('/api/v1/search/hardware?q=Zephyrus');
        $res->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.slug', 'asus-rog-zephyrus-g16-2024');
    }
}

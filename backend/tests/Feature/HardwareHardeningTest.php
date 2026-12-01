<?php

namespace Tests\Feature;

use App\Filament\Widgets\HardwareDataQualityWidget;
use App\Models\User;
use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\CpuSpec;
use App\Modules\HardwareCatalog\Models\DataSource;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\Manufacturer;
use App\Modules\Reports\Models\UserBuild;
use App\Modules\Reports\Models\UserBuildItem;
use Database\Seeders\HardwareBaseSeeder;
use Database\Seeders\RolesAndPermissionsSeeder;
use Database\Seeders\WorkloadRulesSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\RateLimiter;
use Laravel\Sanctum\Sanctum;
use Livewire\Livewire;
use Tests\TestCase;

class HardwareHardeningTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(RolesAndPermissionsSeeder::class);
        $this->seed(HardwareBaseSeeder::class);
        $this->seed(WorkloadRulesSeeder::class);
    }

    public function test_builder_report_endpoint_is_rate_limited_to_30_per_minute(): void
    {
        RateLimiter::clear('builder-report');

        $cpu = $this->createSampleCpu('Ryzen 5 7600X', 'amd-ryzen-5-7600x', 'verified');

        for ($i = 1; $i <= 30; $i++) {
            $this->postJson('/api/v1/builder/report', [
                'component_ids' => [$cpu->id],
            ])->assertOk();
        }

        $this->postJson('/api/v1/builder/report', [
            'component_ids' => [$cpu->id],
        ])->assertStatus(429);
    }

    public function test_user_builds_enforce_idor_protection_and_share_token_revocation(): void
    {
        $owner = User::factory()->create();
        $otherUser = User::factory()->create();
        $cpu = $this->createSampleCpu('Core i5-14600K', 'intel-core-i5-14600k', 'verified');

        Sanctum::actingAs($owner);

        $createResponse = $this->postJson('/api/v1/builds', [
            'name' => 'Owner Private Rig',
            'kind' => 'custom_desktop',
            'is_public' => false,
            'items' => [
                ['slot' => 'cpu', 'component_id' => $cpu->id, 'quantity' => 1],
            ],
        ])->assertCreated();

        $buildId = (int) $createResponse->json('data.id');
        $originalToken = (string) $createResponse->json('data.share_token');
        $this->assertNotEmpty($originalToken);

        // Private share token is blocked for guest and non-owner
        $this->app['auth']->forgetGuards();
        $this->getJson("/api/v1/builder/reports/{$originalToken}")->assertForbidden();

        Sanctum::actingAs($otherUser);
        $this->getJson("/api/v1/builder/reports/{$originalToken}")->assertForbidden();

        // IDOR checks on /builds/{build}
        $this->getJson('/api/v1/builds')
            ->assertOk()
            ->assertJsonCount(0, 'data');

        $this->getJson("/api/v1/builds/{$buildId}")->assertForbidden();
        $this->putJson("/api/v1/builds/{$buildId}", ['name' => 'Hacked'])->assertForbidden();
        $this->deleteJson("/api/v1/builds/{$buildId}")->assertForbidden();

        // Owner makes build public and regenerates share token (revoking the old token)
        Sanctum::actingAs($owner);
        $updateResponse = $this->putJson("/api/v1/builds/{$buildId}", [
            'is_public' => true,
            'regenerate_share_token' => true,
        ])->assertOk();

        $newToken = (string) $updateResponse->json('data.share_token');
        $this->assertNotSame($originalToken, $newToken);

        // Old token is revoked (404), new token works publicly (200)
        $this->app['auth']->forgetGuards();
        $this->getJson("/api/v1/builder/reports/{$originalToken}")->assertNotFound();
        $this->getJson("/api/v1/builder/reports/{$newToken}")->assertOk();

        // Other user can view public build, but still cannot update or delete it
        Sanctum::actingAs($otherUser);
        $this->getJson("/api/v1/builds/{$buildId}")->assertOk();
        $this->putJson("/api/v1/builds/{$buildId}", ['name' => 'Hijacked'])->assertForbidden();
        $this->deleteJson("/api/v1/builds/{$buildId}")->assertForbidden();

        // Owner can delete
        Sanctum::actingAs($owner);
        $this->deleteJson("/api/v1/builds/{$buildId}")->assertOk();
        $this->assertDatabaseMissing('user_builds', ['id' => $buildId]);
        $this->assertSame(0, UserBuildItem::query()->where('build_id', $buildId)->count());
        $this->assertSame(0, UserBuild::query()->where('id', $buildId)->count());
    }

    public function test_filament_hardware_data_quality_widget_renders_metrics(): void
    {
        $admin = User::factory()->create();
        $admin->assignRole('admin');
        $this->actingAs($admin);

        $this->createSampleCpu('Ryzen 5 7600X', 'amd-ryzen-5-7600x-w', 'verified');
        $this->createSampleCpu('Ryzen 7 7800X3D', 'amd-ryzen-7-7800x3d-w', 'verified');
        $this->createSampleCpu('Core i5-14600K', 'intel-core-i5-14600k-w', 'needs_review');

        $avgScore = round((float) HardwareComponent::query()->avg('completeness_score'), 1);

        Livewire::test(HardwareDataQualityWidget::class)
            ->assertOk()
            ->assertSee('Total HKB Components')
            ->assertSee('3')
            ->assertSee('Verified Components')
            ->assertSee('2')
            ->assertSee('Needs Review')
            ->assertSee('1')
            ->assertSee('Avg Completeness Score')
            ->assertSee($avgScore.'%');
    }

    private function createSampleCpu(string $model, string $slug, string $status): HardwareComponent
    {
        $cpuTypeId = (int) ComponentType::query()->where('code', 'cpu')->value('id');
        $manufacturerId = (int) Manufacturer::query()->where('slug', 'amd')->value('id');
        $sourceId = (int) DataSource::query()->value('id');

        $component = HardwareComponent::query()->create([
            'type_id' => $cpuTypeId,
            'manufacturer_id' => $manufacturerId,
            'family' => 'Ryzen 7000',
            'model' => $model,
            'display_name' => $model,
            'slug' => $slug,
            'architecture' => 'Zen 4',
            'segment' => 'mainstream',
            'release_year' => 2023,
            'msrp_usd_cents' => 29900,
            'data_status' => $status,
            'source_id' => $sourceId,
            'verified_at' => $status === 'verified' ? now() : null,
        ]);

        $spec = CpuSpec::query()->create([
            'component_id' => $component->id,
            'manufacturer_id' => $manufacturerId,
            'release_year' => 2023,
            'socket' => 'AM5',
            'cores' => 6,
            'threads' => 12,
            'base_clock_mhz' => 4700,
            'boost_clock_mhz' => 5300,
            'l3_cache_mb' => 32.00,
            'tdp_w' => 105,
            'memory_types' => 'DDR5',
            'max_memory_gb' => 128,
            'max_memory_speed_mts' => 5200,
            'pcie_version' => 5.0,
            'pcie_lanes' => 28,
            'has_igpu' => true,
        ]);

        $component->setRelation('cpuSpec', $spec);
        $component->save();

        return $component;
    }
}

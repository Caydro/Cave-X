<?php

namespace Tests\Feature;

use App\Models\Product;
use App\Models\User;
use Database\Seeders\CatalogSeeder;
use Database\Seeders\PcBuilderSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class PcBuilderTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(CatalogSeeder::class);
        $this->seed(PcBuilderSeeder::class);
    }

    public function test_can_fetch_components_by_slot(): void
    {
        $response = $this->getJson('/api/v1/builder/components?slot=cpu');

        $response->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonStructure([
                'data' => [
                    'slot',
                    'components' => [
                        '*' => ['id', 'name_en', 'base_price_piastres', 'primary_image', 'attributes'],
                    ],
                ],
            ]);
    }

    public function test_can_validate_compatible_rig(): void
    {
        $cpu = Product::where('sku', 'CPU-AMD-7800X3D')->firstOrFail();
        $motherboard = Product::where('sku', 'MB-ASUS-B650E-E')->firstOrFail();
        $ram = Product::where('sku', 'RAM-CORSAIR-DDR5-32G')->firstOrFail();
        $psu = Product::where('sku', 'PSU-CORSAIR-RM850X')->firstOrFail();
        $cooler = Product::where('sku', 'CLR-NZXT-KRAKEN-360')->firstOrFail();

        $response = $this->postJson('/api/v1/builder/validate', [
            'components' => [
                'cpu' => $cpu->id,
                'motherboard' => $motherboard->id,
                'ram' => $ram->id,
                'psu' => $psu->id,
                'cooler' => $cooler->id,
            ],
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('data.is_compatible', true)
            ->assertJsonPath('data.populated_slots_count', 5);

        $this->assertGreaterThan(0, $response->json('data.total_tdp_watts'));
        $this->assertGreaterThan(0, $response->json('data.recommended_psu_watts'));
    }

    public function test_detects_socket_incompatibility(): void
    {
        $cpu = Product::where('sku', 'CPU-AMD-7800X3D')->firstOrFail(); // AM5
        $motherboard = Product::where('sku', 'MB-MSI-Z790-TOMAHAWK')->firstOrFail(); // LGA1700

        $response = $this->postJson('/api/v1/builder/validate', [
            'components' => [
                'cpu' => $cpu->id,
                'motherboard' => $motherboard->id,
            ],
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('data.is_compatible', false);

        $checks = collect($response->json('data.checks'));
        $socketCheck = $checks->firstWhere('key', 'socket');
        $this->assertNotNull($socketCheck);
        $this->assertEquals('error', $socketCheck['status']);
    }

    public function test_can_save_rig_and_view_by_share_code(): void
    {
        $user = User::factory()->create();
        $cpu = Product::where('sku', 'CPU-AMD-7800X3D')->firstOrFail();
        $mb = Product::where('sku', 'MB-ASUS-B650E-E')->firstOrFail();

        $saveResponse = $this->actingAs($user, 'sanctum')->postJson('/api/v1/builder/save', [
            'title' => 'Cyber Beast Rig 2026',
            'components' => [
                'cpu' => $cpu->id,
                'motherboard' => $mb->id,
            ],
        ]);

        $saveResponse->assertStatus(201)
            ->assertJsonPath('success', true);

        $shareCode = $saveResponse->json('data.share_code');
        $this->assertNotEmpty($shareCode);

        // View shared build anonymously
        $viewResponse = $this->getJson("/api/v1/builder/rig/{$shareCode}");
        $viewResponse->assertStatus(200)
            ->assertJsonPath('data.title', 'Cyber Beast Rig 2026')
            ->assertJsonPath('data.share_code', $shareCode);
    }

    public function test_can_add_rig_components_to_cart_in_one_atomic_call(): void
    {
        $cpu = Product::where('sku', 'CPU-AMD-7800X3D')->firstOrFail();
        $mb = Product::where('sku', 'MB-ASUS-B650E-E')->firstOrFail();

        $response = $this->withHeader('X-Guest-Id', 'guest_pc_builder_test_123')
            ->postJson('/api/v1/builder/add-to-cart', [
                'component_ids' => [$cpu->id, $mb->id],
            ]);

        $response->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.added_items_count', 2);

        $this->assertGreaterThan(0, $response->json('data.cart.items_count'));
    }
}

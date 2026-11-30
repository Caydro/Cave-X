<?php

namespace Tests\Feature;

use Database\Seeders\CatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CatalogTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(CatalogSeeder::class);
    }

    public function test_can_get_home_sections(): void
    {
        $response = $this->getJson('/api/v1/home/sections');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
            ])
            ->assertJsonStructure([
                'data' => [
                    'server_time',
                    'flash_deals',
                    'categories',
                    'top_sellers',
                    'cave_originals',
                ],
            ]);
    }

    public function test_can_get_categories_tree(): void
    {
        $response = $this->getJson('/api/v1/categories');

        $response->assertStatus(200)
            ->assertJson(['success' => true])
            ->assertJsonStructure([
                'data' => [
                    '*' => [
                        'id',
                        'slug',
                        'name',
                        'children',
                    ],
                ],
            ]);
    }

    public function test_can_get_brands_list(): void
    {
        $response = $this->getJson('/api/v1/brands');

        $response->assertStatus(200)
            ->assertJson(['success' => true])
            ->assertJsonStructure([
                'data' => [
                    '*' => [
                        'id',
                        'slug',
                        'name',
                    ],
                ],
            ]);
    }

    public function test_can_list_products_with_pagination_and_meta(): void
    {
        $response = $this->getJson('/api/v1/products?per_page=2');

        $response->assertStatus(200)
            ->assertJson(['success' => true])
            ->assertJsonStructure([
                'data' => [
                    '*' => [
                        'id',
                        'uuid',
                        'slug',
                        'sku',
                        'name',
                        'base_price_piastres',
                        'effective_price_piastres',
                        'currency',
                        'stock_status',
                    ],
                ],
                'meta' => [
                    'current_page',
                    'last_page',
                    'per_page',
                    'total',
                ],
            ]);

        $this->assertEquals(2, $response->json('meta.per_page'));
    }

    public function test_can_filter_products_by_category(): void
    {
        $response = $this->getJson('/api/v1/products?category_slug=graphics-cards-gpu');

        $response->assertStatus(200);
        $items = $response->json('data');
        $this->assertNotEmpty($items);
        $this->assertEquals('GPU-ASUS-4080S-16G', $items[0]['sku']);
    }

    public function test_can_filter_products_by_dynamic_specification(): void
    {
        $response = $this->getJson('/api/v1/products?specs[socket]=AM5');

        $response->assertStatus(200);
        $items = $response->json('data');
        $this->assertNotEmpty($items);
        $this->assertEquals('CPU-AMD-7800X3D', $items[0]['sku']);
    }

    public function test_can_get_product_detail_by_slug(): void
    {
        $response = $this->getJson('/api/v1/products/asus-rog-strix-geforce-rtx-4080-super-16gb');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'sku' => 'GPU-ASUS-4080S-16G',
                    'currency' => 'EGP',
                ],
            ])
            ->assertJsonStructure([
                'data' => [
                    'id',
                    'slug',
                    'specifications',
                    'images',
                    'brand',
                    'category',
                ],
            ]);
    }

    public function test_can_lookup_product_by_barcode(): void
    {
        $response = $this->getJson('/api/v1/products/by-barcode/471138743128');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'sku' => 'GPU-ASUS-4080S-16G',
                ],
            ]);
    }

    public function test_product_not_found_returns_404(): void
    {
        $response = $this->getJson('/api/v1/products/non-existent-gpu');

        $response->assertStatus(404)
            ->assertJson([
                'success' => false,
                'message' => 'Product not found',
            ]);
    }

    public function test_search_endpoint_returns_matching_results_and_facets(): void
    {
        $response = $this->getJson('/api/v1/search?q=Ryzen');

        $response->assertStatus(200)
            ->assertJson(['success' => true])
            ->assertJsonStructure([
                'data' => [
                    'query',
                    'items',
                    'facets' => [
                        'total_matches',
                        'categories',
                        'brands',
                    ],
                ],
            ]);

        $this->assertGreaterThanOrEqual(1, count($response->json('data.items')));
    }

    public function test_search_suggestions_returns_autocomplete_data(): void
    {
        $response = $this->getJson('/api/v1/search/suggestions?q=ASUS');

        $response->assertStatus(200)
            ->assertJson(['success' => true])
            ->assertJsonStructure([
                'data' => [
                    'products',
                    'categories',
                    'brands',
                ],
            ]);
    }
}

<?php

namespace Tests\Feature;

use App\Models\Brand;
use App\Models\Category;
use App\Models\Inventory;
use App\Models\Product;
use App\Models\User;
use Database\Seeders\CatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class WishlistCompareTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(CatalogSeeder::class);
    }

    public function test_unauthenticated_user_cannot_access_wishlist(): void
    {
        $this->getJson('/api/v1/wishlist')
            ->assertStatus(401);
    }

    public function test_user_can_toggle_and_list_wishlist(): void
    {
        $user = User::factory()->create();
        $product = Product::active()->first();

        // Add to wishlist
        $toggleAdd = $this->actingAs($user, 'sanctum')
            ->postJson('/api/v1/wishlist/toggle', [
                'product_id' => $product->id,
            ]);

        $toggleAdd->assertStatus(201)
            ->assertJsonPath('data.is_in_wishlist', true);

        // List wishlist
        $listResponse = $this->actingAs($user, 'sanctum')
            ->getJson('/api/v1/wishlist');

        $listResponse->assertStatus(200)
            ->assertJsonCount(1, 'data');

        // Toggle again to remove
        $toggleRemove = $this->actingAs($user, 'sanctum')
            ->postJson('/api/v1/wishlist/toggle', [
                'product_id' => $product->id,
            ]);

        $toggleRemove->assertStatus(200)
            ->assertJsonPath('data.is_in_wishlist', false);

        // Wishlist should now be empty
        $emptyList = $this->actingAs($user, 'sanctum')
            ->getJson('/api/v1/wishlist');

        $emptyList->assertStatus(200)
            ->assertJsonCount(0, 'data');
    }

    public function test_compare_allows_max_3_products_and_returns_specs_matrix(): void
    {
        $products = Product::active()->get();
        // Ensure we have at least 4 products by creating a 4th one
        $category = Category::first();
        $brand = Brand::first();
        $fourthProduct = Product::create([
            'category_id' => $category->id,
            'brand_id' => $brand->id,
            'slug' => 'test-compare-4',
            'sku' => 'TEST-COMPARE-004',
            'name_en' => 'Test Compare Item 4',
            'name_ar' => 'عنصر مقارنة تجريبي 4',
            'description_en' => 'Desc',
            'description_ar' => 'وصف',
            'base_price_piastres' => 500000,
            'is_active' => true,
        ]);
        Inventory::create([
            'product_id' => $fourthProduct->id,
            'quantity_on_hand' => 10,
            'quantity_reserved' => 0,
            'safety_stock_threshold' => 2,
        ]);

        $compareProducts = Product::active()->take(4)->get();
        $guestId = 'guest_compare_tester';

        // Add first 3 products
        for ($i = 0; $i < 3; $i++) {
            $response = $this->withHeader('X-Guest-Id', $guestId)
                ->postJson('/api/v1/compare/toggle', [
                    'product_id' => $compareProducts[$i]->id,
                ]);

            $response->assertStatus(201)
                ->assertJsonPath('data.is_in_compare', true);
        }

        // Try adding 4th product -> Should fail with 422
        $fourthResponse = $this->withHeader('X-Guest-Id', $guestId)
            ->postJson('/api/v1/compare/toggle', [
                'product_id' => $compareProducts[3]->id,
            ]);

        $fourthResponse->assertStatus(422)
            ->assertJson([
                'success' => false,
                'message' => 'You can compare a maximum of 3 products at a time.',
            ]);

        // Get compare matrix
        $matrixResponse = $this->withHeader('X-Guest-Id', $guestId)
            ->getJson('/api/v1/compare');

        $matrixResponse->assertStatus(200)
            ->assertJsonPath('data.count', 3)
            ->assertJsonStructure([
                'data' => [
                    'count',
                    'max_allowed',
                    'products' => [
                        '*' => [
                            'id',
                            'name_en',
                            'effective_price_piastres',
                            'stock_status',
                        ],
                    ],
                    'matrix' => [
                        '*' => [
                            'name_en',
                            'values',
                        ],
                    ],
                ],
            ]);

        // Clear compare list
        $clearResponse = $this->withHeader('X-Guest-Id', $guestId)
            ->deleteJson('/api/v1/compare');

        $clearResponse->assertStatus(200);

        // Verify empty
        $emptyMatrix = $this->withHeader('X-Guest-Id', $guestId)
            ->getJson('/api/v1/compare');

        $emptyMatrix->assertStatus(200)
            ->assertJsonPath('data.count', 0);
    }
}

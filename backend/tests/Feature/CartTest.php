<?php

namespace Tests\Feature;

use App\Models\Cart;
use App\Models\Product;
use App\Models\User;
use Database\Seeders\CatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CartTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(CatalogSeeder::class);
    }

    public function test_guest_can_add_item_to_cart_with_guest_id_header(): void
    {
        $product = Product::active()->first();
        $guestId = 'guest_test_token_123';

        $response = $this->withHeader('X-Guest-Id', $guestId)
            ->postJson('/api/v1/cart/items', [
                'product_id' => $product->id,
                'quantity' => 2,
            ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Item added to cart.',
            ])
            ->assertJsonStructure([
                'data' => [
                    'cart_id',
                    'cart_uuid',
                    'currency',
                    'tax_rate_percent',
                    'subtotal_piastres',
                    'tax_piastres',
                    'shipping_fee_piastres',
                    'total_piastres',
                    'items_count',
                    'items' => [
                        '*' => [
                            'id',
                            'product_id',
                            'name_en',
                            'unit_price_piastres',
                            'quantity',
                            'total_price_piastres',
                            'available_stock',
                            'is_in_stock',
                        ],
                    ],
                ],
            ]);

        $this->assertDatabaseHas('cart_items', [
            'product_id' => $product->id,
            'quantity' => 2,
        ]);
    }

    public function test_pricing_calculation_applies_integer_piastres_and_14_percent_vat(): void
    {
        $product = Product::active()->first();
        $guestId = 'guest_calc_test';

        $response = $this->withHeader('X-Guest-Id', $guestId)
            ->postJson('/api/v1/cart/items', [
                'product_id' => $product->id,
                'quantity' => 1,
            ]);

        $response->assertStatus(200);
        $data = $response->json('data');

        $expectedUnitPrice = $product->sale_price_piastres ?? $product->base_price_piastres;
        $expectedSubtotal = $expectedUnitPrice * 1;
        $expectedTax = (int) round(($expectedSubtotal * 14) / 100);
        $expectedShipping = ($expectedSubtotal >= 100000) ? 0 : 5000;
        $expectedTotal = $expectedSubtotal + $expectedTax + $expectedShipping;

        $this->assertEquals($expectedSubtotal, $data['subtotal_piastres']);
        $this->assertEquals($expectedTax, $data['tax_piastres']);
        $this->assertEquals($expectedShipping, $data['shipping_fee_piastres']);
        $this->assertEquals($expectedTotal, $data['total_piastres']);
    }

    public function test_cannot_add_item_exceeding_available_inventory(): void
    {
        $product = Product::active()->first();
        $inventory = $product->inventory;
        $inventory->update([
            'quantity_on_hand' => 3,
            'quantity_reserved' => 0,
        ]);

        $response = $this->withHeader('X-Guest-Id', 'guest_stock_test')
            ->postJson('/api/v1/cart/items', [
                'product_id' => $product->id,
                'quantity' => 5, // Exceeds available stock of 3
            ]);

        $response->assertStatus(422)
            ->assertJson([
                'success' => false,
            ]);
    }

    public function test_can_update_item_quantity_and_remove_item(): void
    {
        $product = Product::active()->first();
        $guestId = 'guest_update_remove';

        // Add 1
        $addResponse = $this->withHeader('X-Guest-Id', $guestId)
            ->postJson('/api/v1/cart/items', [
                'product_id' => $product->id,
                'quantity' => 1,
            ]);
        $addResponse->assertStatus(200);
        $itemId = $addResponse->json('data.items.0.id');

        // Update to 2
        $updateResponse = $this->withHeader('X-Guest-Id', $guestId)
            ->patchJson("/api/v1/cart/items/{$itemId}", [
                'quantity' => 2,
            ]);
        $updateResponse->assertStatus(200)
            ->assertJsonPath('data.items_count', 2);

        // Remove item
        $removeResponse = $this->withHeader('X-Guest-Id', $guestId)
            ->deleteJson("/api/v1/cart/items/{$itemId}");

        $removeResponse->assertStatus(200)
            ->assertJsonPath('data.items_count', 0);
    }

    public function test_guest_cart_merges_into_user_cart_on_login(): void
    {
        $product = Product::active()->first();
        $guestId = 'guest_merge_123';

        // Add to guest cart
        $this->withHeader('X-Guest-Id', $guestId)
            ->postJson('/api/v1/cart/items', [
                'product_id' => $product->id,
                'quantity' => 2,
            ]);

        $user = User::factory()->create();

        // Merge call as authenticated user
        $response = $this->actingAs($user, 'sanctum')
            ->postJson('/api/v1/cart/merge', [
                'guest_id' => $guestId,
            ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Guest cart merged successfully.',
            ])
            ->assertJsonPath('data.items_count', 2);

        // Guest cart should now be deleted
        $this->assertDatabaseMissing('carts', [
            'guest_id' => $guestId,
        ]);

        // User cart should contain the items
        $userCart = Cart::where('user_id', $user->id)->first();
        $this->assertNotNull($userCart);
        $this->assertEquals(2, $userCart->items()->first()->quantity);
    }
}

<?php

namespace Tests\Feature;

use App\Models\Address;
use App\Models\Cart;
use App\Models\Order;
use App\Models\Product;
use App\Models\User;
use Database\Seeders\CatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CheckoutTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(CatalogSeeder::class);
    }

    protected function setupUserWithCartAndAddress(int $quantity = 1): array
    {
        $user = User::factory()->create();
        $address = Address::create([
            'user_id' => $user->id,
            'recipient_name' => 'Kareem Tarek',
            'phone' => '+201009876543',
            'street_address' => 'Zamalek, 26th of July St',
            'city' => 'Cairo',
            'state_governorate' => 'Cairo',
            'is_default' => true,
        ]);

        $product = Product::active()->first();
        $cart = Cart::firstOrCreate(['user_id' => $user->id]);
        $cart->items()->create([
            'product_id' => $product->id,
            'quantity' => $quantity,
        ]);

        return [$user, $address, $product, $cart];
    }

    public function test_can_get_checkout_summary(): void
    {
        [$user, $address, $product, $cart] = $this->setupUserWithCartAndAddress();

        $response = $this->actingAs($user, 'sanctum')
            ->getJson('/api/v1/checkout/summary');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
            ])
            ->assertJsonStructure([
                'data' => [
                    'cart',
                    'addresses',
                    'default_address',
                    'delivery_methods',
                    'payment_methods',
                ],
            ]);
    }

    public function test_can_place_order_with_cash_on_delivery(): void
    {
        [$user, $address, $product, $cart] = $this->setupUserWithCartAndAddress(1);
        $initialReserved = $product->inventory->quantity_reserved;

        $response = $this->actingAs($user, 'sanctum')
            ->postJson('/api/v1/checkout/process', [
                'address_id' => $address->id,
                'delivery_method' => 'standard',
                'payment_method' => 'cod',
                'notes' => 'Please call before arrival.',
            ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Order placed successfully.',
            ])
            ->assertJsonPath('data.status', 'confirmed')
            ->assertJsonPath('data.payment_status', 'unpaid')
            ->assertJsonPath('data.delivery_method', 'standard');

        $orderId = $response->json('data.id');

        // Order item snapshot check
        $this->assertDatabaseHas('order_items', [
            'order_id' => $orderId,
            'product_id' => $product->id,
            'snapshot_product_name' => $product->name_en,
            'quantity' => 1,
        ]);

        // Stock reserved increment check
        $product->inventory->refresh();
        $this->assertEquals($initialReserved + 1, $product->inventory->quantity_reserved);

        // Cart should now be empty
        $this->assertDatabaseMissing('cart_items', [
            'cart_id' => $cart->id,
        ]);
    }

    public function test_can_place_order_with_card_payment_and_deduct_inventory(): void
    {
        [$user, $address, $product, $cart] = $this->setupUserWithCartAndAddress(2);
        $initialOnHand = $product->inventory->quantity_on_hand;

        $response = $this->actingAs($user, 'sanctum')
            ->postJson('/api/v1/checkout/process', [
                'address_id' => $address->id,
                'delivery_method' => 'express',
                'payment_method' => 'card',
                'payment_payload' => ['card_token' => 'tok_visa_valid_123'],
            ]);

        $response->assertStatus(201)
            ->assertJsonPath('data.status', 'confirmed')
            ->assertJsonPath('data.payment_status', 'captured');

        $this->assertNotNull($response->json('data.paid_at'));

        // Physical on-hand stock must be decremented by 2
        $product->inventory->refresh();
        $this->assertEquals($initialOnHand - 2, $product->inventory->quantity_on_hand);

        // Payment record must be successful
        $this->assertDatabaseHas('payments', [
            'order_id' => $response->json('data.id'),
            'gateway' => 'paymob',
            'status' => 'successful',
        ]);
    }

    public function test_idempotent_checkout_prevents_duplicate_orders(): void
    {
        [$user, $address, $product, $cart] = $this->setupUserWithCartAndAddress(1);
        $idempotencyKey = 'idemp_key_test_998877';

        // First attempt
        $res1 = $this->actingAs($user, 'sanctum')
            ->withHeader('Idempotency-Key', $idempotencyKey)
            ->postJson('/api/v1/checkout/process', [
                'address_id' => $address->id,
                'delivery_method' => 'standard',
                'payment_method' => 'cod',
            ]);
        $res1->assertStatus(201);
        $orderNumber1 = $res1->json('data.order_number');

        // Immediate duplicate request with same idempotency key
        $res2 = $this->actingAs($user, 'sanctum')
            ->withHeader('Idempotency-Key', $idempotencyKey)
            ->postJson('/api/v1/checkout/process', [
                'address_id' => $address->id,
                'delivery_method' => 'standard',
                'payment_method' => 'cod',
            ]);
        $res2->assertStatus(201);
        $orderNumber2 = $res2->json('data.order_number');

        $this->assertEquals($orderNumber1, $orderNumber2);
        $this->assertEquals(1, Order::where('idempotency_key', $idempotencyKey)->count());
    }

    public function test_cannot_checkout_with_empty_cart(): void
    {
        $user = User::factory()->create();
        $address = Address::create([
            'user_id' => $user->id,
            'recipient_name' => 'User',
            'phone' => '+201000000000',
            'street_address' => 'Street',
            'city' => 'Cairo',
            'state_governorate' => 'Cairo',
        ]);

        $response = $this->actingAs($user, 'sanctum')
            ->postJson('/api/v1/checkout/process', [
                'address_id' => $address->id,
                'delivery_method' => 'standard',
                'payment_method' => 'cod',
            ]);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['cart']);
    }

    public function test_user_can_list_and_view_their_orders(): void
    {
        [$user, $address, $product, $cart] = $this->setupUserWithCartAndAddress(1);

        $orderRes = $this->actingAs($user, 'sanctum')
            ->postJson('/api/v1/checkout/process', [
                'address_id' => $address->id,
                'delivery_method' => 'standard',
                'payment_method' => 'cod',
            ]);
        $orderNumber = $orderRes->json('data.order_number');

        // List orders
        $listRes = $this->actingAs($user, 'sanctum')
            ->getJson('/api/v1/orders');
        $listRes->assertStatus(200)
            ->assertJsonCount(1, 'data');

        // Show single order
        $showRes = $this->actingAs($user, 'sanctum')
            ->getJson("/api/v1/orders/{$orderNumber}");
        $showRes->assertStatus(200)
            ->assertJsonPath('data.order_number', $orderNumber)
            ->assertJsonPath('data.address.recipient_name', 'Kareem Tarek');
    }
}

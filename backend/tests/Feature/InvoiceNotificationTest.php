<?php

namespace Tests\Feature;

use App\Models\Address;
use App\Models\Cart;
use App\Models\Product;
use App\Models\User;
use Database\Seeders\CatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class InvoiceNotificationTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(CatalogSeeder::class);
    }

    protected function setupUserAndOrder(): array
    {
        $user = User::factory()->create();
        $address = Address::create([
            'user_id' => $user->id,
            'recipient_name' => 'Gamal Abdelnasser',
            'phone' => '+201011223344',
            'street_address' => 'Tahrir Square 1',
            'city' => 'Cairo',
            'state_governorate' => 'Cairo',
            'is_default' => true,
        ]);

        $product = Product::active()->first();
        $cart = Cart::firstOrCreate(['user_id' => $user->id]);
        $cart->items()->create([
            'product_id' => $product->id,
            'quantity' => 1,
        ]);

        $checkoutResponse = $this->actingAs($user, 'sanctum')
            ->postJson('/api/v1/checkout/process', [
                'address_id' => $address->id,
                'delivery_method' => 'standard',
                'payment_method' => 'cod',
            ]);

        $orderNumber = $checkoutResponse->json('data.order_number');

        return [$user, $orderNumber];
    }

    public function test_can_retrieve_json_invoice_with_egyptian_tax_details(): void
    {
        [$user, $orderNumber] = $this->setupUserAndOrder();

        $response = $this->actingAs($user, 'sanctum')
            ->getJson("/api/v1/orders/{$orderNumber}/invoice");

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
            ])
            ->assertJsonPath('data.seller.tax_registration_number', 'TRN-784-930-112')
            ->assertJsonPath('data.seller.commercial_registration', 'CR-1049281')
            ->assertJsonStructure([
                'data' => [
                    'invoice_number',
                    'order_number',
                    'issue_date',
                    'seller',
                    'customer',
                    'financials',
                    'payment',
                    'items',
                ],
            ]);
    }

    public function test_can_render_html_print_invoice(): void
    {
        [$user, $orderNumber] = $this->setupUserAndOrder();

        $response = $this->actingAs($user, 'sanctum')
            ->get("/api/v1/orders/{$orderNumber}/invoice?format=html");

        $response->assertStatus(200)
            ->assertHeader('Content-Type', 'text/html; charset=UTF-8')
            ->assertSee('CAVE X // HARDWARE')
            ->assertSee('TRN-784-930-112');
    }

    public function test_order_creation_triggers_notification_and_user_can_manage_notifications(): void
    {
        [$user, $orderNumber] = $this->setupUserAndOrder();

        // 1. Check user has 1 unread notification from order creation
        $listRes = $this->actingAs($user, 'sanctum')
            ->getJson('/api/v1/notifications');

        $listRes->assertStatus(200)
            ->assertJsonPath('meta.unread_count', 1)
            ->assertJsonCount(1, 'data');

        $notificationId = $listRes->json('data.0.id');

        // 2. Mark specific notification as read
        $readRes = $this->actingAs($user, 'sanctum')
            ->patchJson("/api/v1/notifications/{$notificationId}/read");

        $readRes->assertStatus(200)
            ->assertJsonPath('data.unread_count', 0);

        // 3. Mark all as read
        $readAllRes = $this->actingAs($user, 'sanctum')
            ->patchJson('/api/v1/notifications/read-all');

        $readAllRes->assertStatus(200)
            ->assertJsonPath('data.unread_count', 0);
    }
}

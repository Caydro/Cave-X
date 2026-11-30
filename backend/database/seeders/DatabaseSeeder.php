<?php

namespace Database\Seeders;

use App\Models\Address;
use App\Models\Cart;
use App\Models\CartItem;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\OrderStatusHistory;
use App\Models\Payment;
use App\Models\Product;
use App\Models\SavedBuild;
use App\Models\SavedBuildItem;
use App\Models\User;
use App\Models\Wishlist;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database with complete production data.
     */
    public function run(): void
    {
        // 1. Roles & Permissions
        $this->call(RolesAndPermissionsSeeder::class);

        // 2. Users (Password for all: password)
        $admin = User::firstOrCreate(['email' => 'admin@cavex.store'], [
            'name' => 'Cave X Super Admin',
            'phone' => '+201000000001',
            'password' => Hash::make('password'),
            'status' => 'active',
            'email_verified_at' => now(),
            'phone_verified_at' => now(),
        ]);
        $admin->assignRole('admin');

        $staff = User::firstOrCreate(['email' => 'staff@cavex.store'], [
            'name' => 'Ahmed Cave Staff',
            'phone' => '+201000000002',
            'password' => Hash::make('password'),
            'status' => 'active',
            'email_verified_at' => now(),
            'phone_verified_at' => now(),
        ]);
        $staff->assignRole('staff');

        $customer = User::firstOrCreate(['email' => 'customer@cavex.store'], [
            'name' => 'Omar Hassan Customer',
            'phone' => '+201012345678',
            'password' => Hash::make('password'),
            'status' => 'active',
            'email_verified_at' => now(),
            'phone_verified_at' => now(),
        ]);
        $customer->assignRole('customer');

        $localCustomer = User::firstOrCreate(['email' => 'customer@cavex.local'], [
            'name' => 'Cave X Customer',
            'phone' => '+201099999999',
            'password' => Hash::make('password'),
            'status' => 'active',
            'email_verified_at' => now(),
            'phone_verified_at' => now(),
        ]);
        $localCustomer->assignRole('customer');

        // 3. Catalog Products & Categories
        $this->call(CatalogSeeder::class);

        // 4. PC Builder Components & Categories
        $this->call(PcBuilderSeeder::class);

        // 5. Customer Addresses (Egypt Governorates)
        $addr1 = Address::firstOrCreate(['user_id' => $customer->id, 'street_address' => '90th North Street, Building 14B'], [
            'uuid' => (string) Str::uuid(),
            'recipient_name' => 'Omar Hassan',
            'phone' => '+201012345678',
            'building_no' => '14B',
            'floor_no' => '3',
            'apartment_no' => '302',
            'city' => 'New Cairo',
            'state_governorate' => 'Cairo',
            'postal_code' => '11835',
            'is_default' => true,
        ]);

        $addr2 = Address::firstOrCreate(['user_id' => $customer->id, 'street_address' => 'Smart Village, Building B12'], [
            'uuid' => (string) Str::uuid(),
            'recipient_name' => 'Omar Hassan (Work)',
            'phone' => '+201012345678',
            'building_no' => 'B12',
            'floor_no' => '1',
            'apartment_no' => '10',
            'city' => '6th of October / Sheikh Zayed',
            'state_governorate' => 'Giza',
            'postal_code' => '12577',
            'is_default' => false,
        ]);

        // 6. Customer Cart & Wishlist
        $cart = Cart::firstOrCreate(['user_id' => $customer->id]);
        $cpu = Product::where('sku', 'CPU-AMD-7800X3D')->first();
        $gpu = Product::where('sku', 'GPU-ASUS-4080S-16G')->first();
        $mb = Product::where('sku', 'MB-ASUS-B650E-E')->first();
        $ram = Product::where('sku', 'RAM-CORSAIR-DDR5-32G')->first();
        $case = Product::where('sku', 'CASE-CVX-SENTINEL')->first();
        $psu = Product::where('sku', 'PSU-CORSAIR-RM850X')->first();

        if ($cpu && $cart) {
            CartItem::firstOrCreate([
                'cart_id' => $cart->id,
                'product_id' => $cpu->id,
            ], [
                'quantity' => 1,
            ]);
        }

        if ($gpu) {
            Wishlist::firstOrCreate([
                'user_id' => $customer->id,
                'product_id' => $gpu->id,
            ]);
        }

        // 7. Customer Orders
        if ($cpu && $gpu && $addr1) {
            $order = Order::firstOrCreate(['order_number' => 'CVX-20261130-1001'], [
                'uuid' => (string) Str::uuid(),
                'user_id' => $customer->id,
                'address_id' => $addr1->id,
                'status' => 'confirmed',
                'payment_status' => 'paid',
                'delivery_method' => 'express',
                'currency' => 'EGP',
                'subtotal_piastres' => 7099800,
                'discount_piastres' => 0,
                'shipping_fee_piastres' => 0,
                'tax_piastres' => 993972,
                'total_piastres' => 8093772,
                'notes' => 'Please call recipient upon arrival at Gate 4.',
            ]);

            OrderItem::firstOrCreate(['order_id' => $order->id, 'product_id' => $cpu->id], [
                'snapshot_product_name' => $cpu->name_en,
                'snapshot_sku' => $cpu->sku,
                'snapshot_image_url' => $cpu->images->first()?->image_url,
                'unit_price_piastres' => $cpu->sale_price_piastres ?? $cpu->base_price_piastres,
                'tax_rate_percent' => 14.00,
                'quantity' => 1,
                'total_piastres' => $cpu->sale_price_piastres ?? $cpu->base_price_piastres,
            ]);

            OrderItem::firstOrCreate(['order_id' => $order->id, 'product_id' => $gpu->id], [
                'snapshot_product_name' => $gpu->name_en,
                'snapshot_sku' => $gpu->sku,
                'snapshot_image_url' => $gpu->images->first()?->image_url,
                'unit_price_piastres' => $gpu->sale_price_piastres ?? $gpu->base_price_piastres,
                'tax_rate_percent' => 14.00,
                'quantity' => 1,
                'total_piastres' => $gpu->sale_price_piastres ?? $gpu->base_price_piastres,
            ]);

            OrderStatusHistory::create([
                'order_id' => $order->id,
                'previous_status' => null,
                'new_status' => 'pending',
                'note' => 'Order initiated by customer.',
            ]);
            OrderStatusHistory::create([
                'order_id' => $order->id,
                'previous_status' => 'pending',
                'new_status' => 'confirmed',
                'note' => 'Payment verified via Paymob card capture.',
            ]);

            Payment::firstOrCreate(['order_id' => $order->id, 'transaction_id' => 'PMOB_TXN_9981245'], [
                'uuid' => (string) Str::uuid(),
                'gateway' => 'paymob',
                'payment_method' => 'card',
                'amount_piastres' => 8093772,
                'currency' => 'EGP',
                'status' => 'completed',
                'raw_payload' => ['card_last4' => '4242', 'brand' => 'Visa'],
            ]);
        }

        // 8. Saved PC Rig Build
        if ($cpu && $mb && $ram && $gpu && $case && $psu) {
            $savedBuild = SavedBuild::firstOrCreate(['share_code' => 'CVX-RIG-ALPHA1'], [
                'uuid' => (string) Str::uuid(),
                'user_id' => $customer->id,
                'title' => 'God Tier 4K Cyber Battlestation',
                'description' => 'Ryzen 7 7800X3D + RTX 4080 Super with Corsair 850W Gold headroom.',
                'total_price_piastres' => 14359800,
                'total_tdp_watts' => 510,
                'recommended_psu_watts' => 750,
                'is_compatible' => true,
                'compatibility_notes' => [
                    ['key' => 'socket', 'status' => 'pass', 'title' => 'Socket Match: AM5', 'description' => 'Ryzen 7 7800X3D pinout natively supported by ROG B650E-E.'],
                    ['key' => 'ram', 'status' => 'pass', 'title' => 'Memory Generation: DDR5', 'description' => 'Corsair DDR5 matches B650E DDR5 DIMM architecture.'],
                    ['key' => 'gpu_clearance', 'status' => 'pass', 'title' => 'GPU Clearance & Space Verified', 'description' => '357mm card length fits within 420mm chassis clearance.'],
                    ['key' => 'power', 'status' => 'pass', 'title' => 'Power Supply Reserve Cleared', 'description' => '850W Gold PSU leaves healthy +340W headroom above 510W TDP.'],
                ],
            ]);

            $slots = [
                'cpu' => $cpu,
                'motherboard' => $mb,
                'ram' => $ram,
                'gpu' => $gpu,
                'case' => $case,
                'psu' => $psu,
            ];

            foreach ($slots as $slotKey => $p) {
                SavedBuildItem::firstOrCreate([
                    'saved_build_id' => $savedBuild->id,
                    'slot_key' => $slotKey,
                ], [
                    'product_id' => $p->id,
                    'quantity' => 1,
                    'unit_price_piastres' => $p->sale_price_piastres ?? $p->base_price_piastres,
                ]);
            }
        }

        // 9. Notifications (Polymorphic Laravel Standard)
        DB::table('notifications')->insert([
            [
                'id' => (string) Str::uuid(),
                'type' => 'App\\Notifications\\OrderStatusUpdatedNotification',
                'notifiable_type' => 'App\\Models\\User',
                'notifiable_id' => $customer->id,
                'data' => json_encode([
                    'type' => 'order_status',
                    'title' => 'Order Confirmed',
                    'body' => 'Your order CVX-20261130-1001 is confirmed and awaiting technician testing.',
                    'icon' => 'check_circle',
                    'action_url' => '/orders/CVX-20261130-1001',
                ]),
                'read_at' => null,
                'created_at' => now()->subHours(2),
                'updated_at' => now(),
            ],
            [
                'id' => (string) Str::uuid(),
                'type' => 'App\\Notifications\\OrderStatusUpdatedNotification',
                'notifiable_type' => 'App\\Models\\User',
                'notifiable_id' => $customer->id,
                'data' => json_encode([
                    'type' => 'order_status',
                    'title' => 'Rig Assembled & Testing',
                    'body' => 'Your custom build CVX-20261130-1001 passed 100% thermal benchmarks.',
                    'icon' => 'precision_manufacturing',
                    'action_url' => '/orders/CVX-20261130-1001',
                ]),
                'read_at' => null,
                'created_at' => now()->subHour(),
                'updated_at' => now(),
            ],
            [
                'id' => (string) Str::uuid(),
                'type' => 'App\\Notifications\\OrderStatusUpdatedNotification',
                'notifiable_type' => 'App\\Models\\User',
                'notifiable_id' => $customer->id,
                'data' => json_encode([
                    'type' => 'promo',
                    'title' => 'New GPU Drop Alert',
                    'body' => 'ASUS ROG Strix RTX 4080 Super now available in flash clearance.',
                    'icon' => 'bolt',
                    'action_url' => '/catalog',
                ]),
                'read_at' => now()->subMinutes(30),
                'created_at' => now()->subHours(5),
                'updated_at' => now(),
            ],
        ]);
    }
}

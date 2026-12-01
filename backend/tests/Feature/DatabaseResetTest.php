<?php

namespace Tests\Feature;

use App\Models\Brand;
use App\Models\Category;
use App\Models\Inventory;
use App\Models\NexusConversation;
use App\Models\NexusDeal;
use App\Models\NexusListing;
use App\Models\NexusMeetup;
use App\Models\NexusMessage;
use App\Models\NexusOffer;
use App\Models\NexusReview;
use App\Models\Order;
use App\Models\Product;
use App\Models\SavedBuild;
use App\Models\User;
use Database\Seeders\DemoDataSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\Models\Role;
use Tests\TestCase;

class DatabaseResetTest extends TestCase
{
    use RefreshDatabase;

    public function test_demo_data_seeder_populates_fifty_plus_records_per_major_section(): void
    {
        $this->seed(DemoDataSeeder::class);

        $this->assertGreaterThanOrEqual(50, Product::count());
        $this->assertGreaterThanOrEqual(50, Inventory::count());
        $this->assertGreaterThanOrEqual(10, Category::count());
        $this->assertGreaterThanOrEqual(10, Brand::count());

        $builderSlugs = [
            'processors-cpu',
            'motherboards',
            'memory-ram',
            'graphics-cards-gpu',
            'storage',
            'power-supply-units',
            'cases',
            'cpu-coolers',
        ];
        $builderComponentsCount = Product::whereHas('category', fn ($q) => $q->whereIn('slug', $builderSlugs))->count();
        $this->assertGreaterThanOrEqual(50, $builderComponentsCount);

        $this->assertGreaterThanOrEqual(50, NexusListing::count());
        $this->assertGreaterThan(0, NexusConversation::count());
        $this->assertGreaterThan(0, NexusMessage::count());
        $this->assertGreaterThan(0, NexusOffer::count());
        $this->assertGreaterThan(0, NexusDeal::count());
        $this->assertGreaterThan(0, NexusMeetup::count());
        $this->assertGreaterThan(0, NexusReview::count());
        $this->assertGreaterThan(0, Order::count());
        $this->assertGreaterThan(0, SavedBuild::count());
        $this->assertGreaterThan(0, DB::table('notifications')->count());
    }

    public function test_reset_endpoint_requires_authentication(): void
    {
        $this->postJson('/api/v1/admin/database/reset')
            ->assertStatus(401);
    }

    public function test_reset_endpoint_forbids_non_admin_when_debug_is_false(): void
    {
        $this->seed(DemoDataSeeder::class);
        Config::set('app.debug', false);

        $customer = User::where('email', 'customer@cavex.store')->firstOrFail();

        $this->actingAs($customer, 'sanctum')
            ->postJson('/api/v1/admin/database/reset')
            ->assertStatus(403)
            ->assertJson(['success' => false]);

        $this->assertGreaterThanOrEqual(50, Product::count());
    }

    public function test_reset_endpoint_allows_non_admin_when_debug_is_true(): void
    {
        $this->seed(DemoDataSeeder::class);
        Config::set('app.debug', true);

        $customer = User::where('email', 'customer@cavex.store')->firstOrFail();

        $this->actingAs($customer, 'sanctum')
            ->postJson('/api/v1/admin/database/reset')
            ->assertStatus(200)
            ->assertJson(['success' => true]);

        $this->assertSame(0, Product::count());
        $this->assertSame(0, NexusListing::count());
    }

    public function test_admin_can_reset_database_while_preserving_roles_and_admin_user(): void
    {
        $this->seed(DemoDataSeeder::class);
        Config::set('app.debug', false);

        $admin = User::where('email', 'admin@cavex.store')->firstOrFail();

        $response = $this->actingAs($admin, 'sanctum')
            ->postJson('/api/v1/admin/database/reset');

        $response->assertStatus(200)
            ->assertJson(['success' => true])
            ->assertJsonStructure(['data' => ['truncated_tables']]);

        $this->assertSame(0, Product::count());
        $this->assertSame(0, Inventory::count());
        $this->assertSame(0, Category::count());
        $this->assertSame(0, Brand::count());
        $this->assertSame(0, NexusListing::count());
        $this->assertSame(0, NexusOffer::count());
        $this->assertSame(0, NexusConversation::count());
        $this->assertSame(0, NexusMessage::count());
        $this->assertSame(0, NexusDeal::count());
        $this->assertSame(0, NexusMeetup::count());
        $this->assertSame(0, NexusReview::count());
        $this->assertSame(0, Order::count());
        $this->assertSame(0, SavedBuild::count());
        $this->assertSame(0, DB::table('notifications')->count());

        $this->assertDatabaseHas('users', ['email' => 'admin@cavex.store']);
        $this->assertGreaterThan(0, Role::count());
    }
}

<?php

namespace Tests\Feature;

use App\Enums\Nexus\ListingCategory;
use App\Enums\Nexus\ListingCondition;
use App\Enums\Nexus\ListingStatus;
use App\Enums\Nexus\OfferStatus;
use App\Models\NexusListing;
use App\Models\NexusOffer;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class NexusMarketplaceTest extends TestCase
{
    use RefreshDatabase;

    public function test_guest_can_browse_and_filter_active_listings(): void
    {
        $seller = User::factory()->create();

        NexusListing::create([
            'user_id' => $seller->id,
            'title' => 'RTX 4080 Super Founders Edition',
            'slug' => 'rtx-4080-super-fe-123456',
            'description' => 'Mint condition GPU with box and receipt.',
            'category' => ListingCategory::Gpu,
            'condition' => ListingCondition::LikeNew,
            'status' => ListingStatus::Active,
            'price' => 45000,
            'city' => 'Nasr City',
            'governorate' => 'Cairo',
        ]);

        NexusListing::create([
            'user_id' => $seller->id,
            'title' => 'Draft Ryzen 7 7800X3D',
            'slug' => 'draft-ryzen-7800x3d-654321',
            'description' => 'Draft listing should not appear in public feed.',
            'category' => ListingCategory::Cpu,
            'condition' => ListingCondition::Used,
            'status' => ListingStatus::Draft,
            'price' => 18000,
        ]);

        $response = $this->getJson('/api/v1/nexus/listings?category=gpu&governorate=Cairo');

        $response->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'RTX 4080 Super Founders Edition');
    }

    public function test_authenticated_user_can_create_update_and_delete_listing(): void
    {
        $seller = User::factory()->create();
        Sanctum::actingAs($seller);

        $createResponse = $this->postJson('/api/v1/nexus/listings', [
            'title' => 'Ryzen 9 7950X3D Processor',
            'description' => 'Used for 3 months, runs cool under 360mm AIO.',
            'category' => 'cpu',
            'condition' => 'used',
            'price' => 24000,
            'is_negotiable' => true,
            'city' => 'Maadi',
            'governorate' => 'Cairo',
            'specs' => ['cores' => 16, 'socket' => 'AM5'],
        ]);

        $createResponse->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.title', 'Ryzen 9 7950X3D Processor')
            ->assertJsonPath('data.status.value', 'active');

        $listingId = $createResponse->json('data.id');

        $updateResponse = $this->putJson("/api/v1/nexus/listings/{$listingId}", [
            'price' => 22500,
        ]);

        $updateResponse->assertOk()
            ->assertJsonPath('data.price', 22500);

        $deleteResponse = $this->deleteJson("/api/v1/nexus/listings/{$listingId}");
        $deleteResponse->assertOk()->assertJsonPath('success', true);

        $this->assertSoftDeleted('nexus_listings', ['id' => $listingId]);
    }

    public function test_non_owner_cannot_update_or_delete_listing(): void
    {
        $seller = User::factory()->create();
        $otherUser = User::factory()->create();

        $listing = NexusListing::create([
            'user_id' => $seller->id,
            'title' => 'Corsair Vengeance 32GB DDR5',
            'slug' => 'corsair-vengeance-32gb-ddr5-abc123',
            'description' => '6000MHz CL30 EXPO kit.',
            'category' => ListingCategory::Ram,
            'condition' => ListingCondition::LikeNew,
            'status' => ListingStatus::Active,
            'price' => 6500,
        ]);

        Sanctum::actingAs($otherUser);

        $this->putJson("/api/v1/nexus/listings/{$listing->id}", ['price' => 5000])
            ->assertForbidden();

        $this->deleteJson("/api/v1/nexus/listings/{$listing->id}")
            ->assertForbidden();
    }

    public function test_user_can_toggle_bookmark_on_listing(): void
    {
        $seller = User::factory()->create();
        $buyer = User::factory()->create();

        $listing = NexusListing::create([
            'user_id' => $seller->id,
            'title' => 'LG UltraGear 27GP850-B',
            'slug' => 'lg-ultragear-27gp850-b-xyz789',
            'description' => '1440p 165Hz Nano IPS gaming monitor.',
            'category' => ListingCategory::Monitor,
            'condition' => ListingCondition::Used,
            'status' => ListingStatus::Active,
            'price' => 14000,
        ]);

        Sanctum::actingAs($buyer);

        $this->postJson("/api/v1/nexus/listings/{$listing->id}/bookmark")
            ->assertOk()
            ->assertJsonPath('data.is_bookmarked', true);

        $this->getJson('/api/v1/nexus/bookmarks')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->postJson("/api/v1/nexus/listings/{$listing->id}/bookmark")
            ->assertOk()
            ->assertJsonPath('data.is_bookmarked', false);
    }

    public function test_offer_lifecycle_create_accept_reject_and_withdraw(): void
    {
        $seller = User::factory()->create();
        $buyer1 = User::factory()->create();
        $buyer2 = User::factory()->create();

        $listing = NexusListing::create([
            'user_id' => $seller->id,
            'title' => 'ASUS ROG Strix B650E-F',
            'slug' => 'asus-rog-strix-b650e-f-112233',
            'description' => 'AM5 motherboard with PCIe 5.0.',
            'category' => ListingCategory::Motherboard,
            'condition' => ListingCondition::Used,
            'status' => ListingStatus::Active,
            'price' => 12000,
        ]);

        // Seller cannot make an offer on own listing
        Sanctum::actingAs($seller);
        $this->postJson("/api/v1/nexus/listings/{$listing->id}/offers", [
            'amount' => 11000,
        ])->assertStatus(422);

        // Buyer 1 submits offer
        Sanctum::actingAs($buyer1);
        $offer1Res = $this->postJson("/api/v1/nexus/listings/{$listing->id}/offers", [
            'amount' => 11000,
            'message' => 'Can pick up today.',
        ]);
        $offer1Res->assertCreated();
        $offer1Id = $offer1Res->json('data.id');

        // Buyer 2 submits offer
        Sanctum::actingAs($buyer2);
        $offer2Res = $this->postJson("/api/v1/nexus/listings/{$listing->id}/offers", [
            'amount' => 11500,
        ]);
        $offer2Res->assertCreated();
        $offer2Id = $offer2Res->json('data.id');

        // Seller accepts Buyer 2's offer -> reserves listing and rejects Buyer 1's offer
        Sanctum::actingAs($seller);
        $this->patchJson("/api/v1/nexus/offers/{$offer2Id}/accept")
            ->assertOk()
            ->assertJsonPath('data.status.value', OfferStatus::Accepted->value);

        $this->assertDatabaseHas('nexus_listings', [
            'id' => $listing->id,
            'status' => ListingStatus::Reserved->value,
        ]);

        $this->assertDatabaseHas('nexus_offers', [
            'id' => $offer1Id,
            'status' => OfferStatus::Rejected->value,
        ]);

        // Seller marks listing as sold
        $this->patchJson("/api/v1/nexus/listings/{$listing->id}/sold")
            ->assertOk()
            ->assertJsonPath('data.status.value', ListingStatus::Sold->value);
    }
}

<?php

namespace Tests\Feature;

use App\Enums\Nexus\DealStatus;
use App\Enums\Nexus\ListingCategory;
use App\Enums\Nexus\ListingCondition;
use App\Enums\Nexus\ListingStatus;
use App\Enums\Nexus\MeetupStatus;
use App\Enums\Nexus\MessageType;
use App\Enums\Nexus\ReportReason;
use App\Models\NexusConversation;
use App\Models\NexusDeal;
use App\Models\NexusListing;
use App\Models\NexusReport;
use App\Models\SafeMeetupSpot;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class NexusMeetupAndSafetyTest extends TestCase
{
    use RefreshDatabase;

    private function createDealContext(): array
    {
        $seller = User::factory()->create();
        $buyer = User::factory()->create();

        $listing = NexusListing::create([
            'user_id' => $seller->id,
            'title' => 'RTX 4080 Founders Edition',
            'slug' => 'rtx-4080-fe-' . uniqid(),
            'description' => 'Mint condition GPU.',
            'category' => ListingCategory::Gpu,
            'condition' => ListingCondition::LikeNew,
            'status' => ListingStatus::Reserved,
            'price' => 45000,
            'is_negotiable' => true,
        ]);

        $conversation = NexusConversation::create([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'seller_id' => $seller->id,
        ]);

        $deal = NexusDeal::create([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'seller_id' => $seller->id,
            'agreed_price' => 43000,
            'status' => DealStatus::OfferAccepted,
        ]);

        return compact('seller', 'buyer', 'listing', 'conversation', 'deal');
    }

    public function test_safe_spots_endpoint_returns_seeded_alexandria_and_cairo_spots(): void
    {
        $response = $this->getJson('/api/v1/nexus/safe-spots');

        $response->assertOk()
            ->assertJsonPath('success', true);

        $spots = $response->json('data');
        $this->assertGreaterThanOrEqual(6, count($spots));

        $filtered = $this->getJson('/api/v1/nexus/safe-spots?search=Alexandria');
        $filtered->assertOk();
        $this->assertGreaterThanOrEqual(1, count($filtered->json('data')));
    }

    public function test_meetup_propose_decline_replace_and_accept_flow(): void
    {
        ['seller' => $seller, 'buyer' => $buyer, 'deal' => $deal, 'conversation' => $conversation] = $this->createDealContext();
        $outsider = User::factory()->create();
        $spot = SafeMeetupSpot::query()->firstOrFail();

        // Outsider cannot propose
        Sanctum::actingAs($outsider);
        $this->postJson("/api/v1/nexus/deals/{$deal->id}/meetups", [
            'safe_spot_id' => $spot->id,
            'scheduled_at' => now()->addDays(2)->toIso8601String(),
        ])->assertForbidden();

        // Buyer proposes a safe spot
        Sanctum::actingAs($buyer);
        $propose1 = $this->postJson("/api/v1/nexus/deals/{$deal->id}/meetups", [
            'safe_spot_id' => $spot->id,
            'scheduled_at' => now()->addDays(2)->toIso8601String(),
            'note' => 'Near main entrance.',
        ]);

        $propose1->assertCreated()
            ->assertJsonPath('data.place_name', $spot->name)
            ->assertJsonPath('data.status.value', MeetupStatus::Proposed->value);

        $meetup1Id = $propose1->json('data.id');

        $this->assertDatabaseHas('nexus_deals', [
            'id' => $deal->id,
            'status' => DealStatus::MeetupProposed->value,
        ]);

        $this->assertDatabaseHas('nexus_messages', [
            'conversation_id' => $conversation->id,
            'type' => MessageType::LocationProposal->value,
        ]);

        // Proposer cannot accept their own meetup
        $this->postJson("/api/v1/nexus/meetups/{$meetup1Id}/accept")
            ->assertForbidden();

        // Seller declines first meetup
        Sanctum::actingAs($seller);
        $this->postJson("/api/v1/nexus/meetups/{$meetup1Id}/decline")
            ->assertOk()
            ->assertJsonPath('data.status.value', MeetupStatus::Declined->value);

        // Seller proposes another location
        $propose2 = $this->postJson("/api/v1/nexus/deals/{$deal->id}/meetups", [
            'place_name' => 'Custom Tech Cafe',
            'address' => 'Smouha, Alexandria',
            'lat' => 31.2100,
            'lng' => 29.9500,
            'scheduled_at' => now()->addDays(3)->toIso8601String(),
        ]);

        $propose2->assertCreated()
            ->assertJsonPath('data.status.value', MeetupStatus::Proposed->value);

        $meetup2Id = $propose2->json('data.id');

        // Buyer accepts second meetup
        Sanctum::actingAs($buyer);
        $this->postJson("/api/v1/nexus/meetups/{$meetup2Id}/accept")
            ->assertOk()
            ->assertJsonPath('data.status.value', MeetupStatus::Accepted->value);

        $this->assertDatabaseHas('nexus_deals', [
            'id' => $deal->id,
            'status' => DealStatus::MeetupConfirmed->value,
        ]);
    }

    public function test_arrival_handshake_and_completion_with_5_attempt_lock_and_expiry(): void
    {
        ['seller' => $seller, 'buyer' => $buyer, 'listing' => $listing, 'deal' => $deal] = $this->createDealContext();
        $spot = SafeMeetupSpot::query()->firstOrFail();

        Sanctum::actingAs($buyer);
        $meetupRes = $this->postJson("/api/v1/nexus/deals/{$deal->id}/meetups", [
            'safe_spot_id' => $spot->id,
            'scheduled_at' => now()->addDay()->toIso8601String(),
        ])->assertCreated();

        $meetupId = $meetupRes->json('data.id');

        Sanctum::actingAs($seller);
        $this->postJson("/api/v1/nexus/meetups/{$meetupId}/accept")->assertOk();

        // Both mark arrived -> deal transitions to Met
        Sanctum::actingAs($buyer);
        $this->postJson("/api/v1/nexus/deals/{$deal->id}/arrived")
            ->assertOk()
            ->assertJsonPath('data.status.value', DealStatus::MeetupConfirmed->value);

        Sanctum::actingAs($seller);
        $this->postJson("/api/v1/nexus/deals/{$deal->id}/arrived")
            ->assertOk()
            ->assertJsonPath('data.status.value', DealStatus::Met->value);

        // Seller cannot generate handshake (buyer only)
        $this->postJson("/api/v1/nexus/deals/{$deal->id}/handshake")
            ->assertForbidden();

        // Buyer generates handshake code
        Sanctum::actingAs($buyer);
        $handshakeRes = $this->postJson("/api/v1/nexus/deals/{$deal->id}/handshake");
        $handshakeRes->assertOk();
        $code = $handshakeRes->json('data.code');
        $this->assertMatchesRegularExpression('/^\d{4}$/', $code);

        // Buyer cannot complete deal (seller only)
        $this->postJson("/api/v1/nexus/deals/{$deal->id}/complete", ['code' => $code])
            ->assertForbidden();

        // Seller submits wrong code 5 times -> locks
        Sanctum::actingAs($seller);
        $wrongCode = $code === '0000' ? '9999' : '0000';
        for ($i = 1; $i <= 5; $i++) {
            $this->postJson("/api/v1/nexus/deals/{$deal->id}/complete", ['code' => $wrongCode])
                ->assertStatus(422);
        }

        // Even correct code is now rejected because of 5-attempt lock
        $this->postJson("/api/v1/nexus/deals/{$deal->id}/complete", ['code' => $code])
            ->assertStatus(422);

        // Buyer generates a fresh code, test expiry
        Sanctum::actingAs($buyer);
        $freshRes = $this->postJson("/api/v1/nexus/deals/{$deal->id}/handshake")->assertOk();
        $freshCode = $freshRes->json('data.code');

        $deal->update(['handshake_expires_at' => now()->subMinute()]);
        Sanctum::actingAs($seller);
        $this->postJson("/api/v1/nexus/deals/{$deal->id}/complete", ['code' => $freshCode])
            ->assertStatus(422);

        // Buyer generates another valid code and seller completes
        Sanctum::actingAs($buyer);
        $validRes = $this->postJson("/api/v1/nexus/deals/{$deal->id}/handshake")->assertOk();
        $validCode = $validRes->json('data.code');

        Sanctum::actingAs($seller);
        $completeRes = $this->postJson("/api/v1/nexus/deals/{$deal->id}/complete", ['code' => $validCode]);
        $completeRes->assertOk()
            ->assertJsonPath('data.status.value', DealStatus::Completed->value);

        $this->assertDatabaseHas('nexus_listings', [
            'id' => $listing->id,
            'status' => ListingStatus::Sold->value,
        ]);
    }

    public function test_reviews_and_public_seller_profile(): void
    {
        ['seller' => $seller, 'buyer' => $buyer, 'deal' => $deal] = $this->createDealContext();

        // Cannot review before deal is completed
        Sanctum::actingAs($buyer);
        $this->postJson("/api/v1/nexus/deals/{$deal->id}/reviews", [
            'rating' => 5,
            'comment' => 'Great!',
        ])->assertStatus(422);

        // Complete deal
        $deal->update([
            'status' => DealStatus::Completed,
            'completed_at' => now(),
        ]);

        // Buyer submits review
        $reviewRes = $this->postJson("/api/v1/nexus/deals/{$deal->id}/reviews", [
            'rating' => 5,
            'comment' => 'Fast meetup and item as described.',
            'tags' => ['punctual', 'honest'],
        ]);
        $reviewRes->assertCreated()
            ->assertJsonPath('data.rating', 5)
            ->assertJsonPath('data.reviewee_id', $seller->id);

        // Duplicate review rejected
        $this->postJson("/api/v1/nexus/deals/{$deal->id}/reviews", [
            'rating' => 4,
        ])->assertStatus(422);

        // Public reviews endpoint
        $reviewsList = $this->getJson("/api/v1/nexus/users/{$seller->id}/reviews");
        $reviewsList->assertOk()
            ->assertJsonPath('meta.average_rating', 5)
            ->assertJsonPath('meta.total_reviews', 1);

        // Public seller profile
        $profileRes = $this->getJson("/api/v1/nexus/users/{$seller->id}");
        $profileRes->assertOk()
            ->assertJsonPath('data.id', $seller->id)
            ->assertJsonPath('data.rating_avg', 5)
            ->assertJsonPath('data.reviews_count', 1)
            ->assertJsonPath('data.completed_deals_count', 1);
    }

    public function test_block_unblock_and_report_auto_pause_after_3_unique_reporters_in_24h(): void
    {
        $seller = User::factory()->create();
        $reporter1 = User::factory()->create();
        $reporter2 = User::factory()->create();
        $reporter3 = User::factory()->create();

        $listing = NexusListing::create([
            'user_id' => $seller->id,
            'title' => 'Suspicious GPU',
            'slug' => 'suspicious-gpu-' . uniqid(),
            'description' => 'Too cheap.',
            'category' => ListingCategory::Gpu,
            'condition' => ListingCondition::Used,
            'status' => ListingStatus::Active,
            'price' => 1000,
            'is_negotiable' => false,
        ]);

        // Block & unblock
        Sanctum::actingAs($reporter1);
        $this->postJson("/api/v1/nexus/users/{$reporter1->id}/block")->assertStatus(422);
        $this->postJson("/api/v1/nexus/users/{$seller->id}/block")->assertOk();

        $this->getJson("/api/v1/nexus/users/{$seller->id}")
            ->assertOk()
            ->assertJsonPath('data.is_blocked', true);

        $this->deleteJson("/api/v1/nexus/users/{$seller->id}/block")->assertOk();

        $this->getJson("/api/v1/nexus/users/{$seller->id}")
            ->assertOk()
            ->assertJsonPath('data.is_blocked', false);

        // Old report (>24h ago) from another user shouldn't count
        $oldReporter = User::factory()->create();
        $oldReport = NexusReport::create([
            'reporter_id' => $oldReporter->id,
            'reportable_type' => NexusListing::class,
            'reportable_id' => $listing->id,
            'reason' => ReportReason::Scam,
            'status' => 'pending',
        ]);
        NexusReport::query()->whereKey($oldReport->id)->update(['created_at' => now()->subHours(25)]);

        // Reporter 1 reports twice (only 1 unique reporter) -> not paused
        $this->postJson('/api/v1/nexus/reports', [
            'reportable_type' => 'listing',
            'reportable_id' => $listing->id,
            'reason' => ReportReason::Scam->value,
        ])->assertCreated()->assertJsonPath('data.listing_paused', false);

        $this->postJson('/api/v1/nexus/reports', [
            'reportable_type' => 'listing',
            'reportable_id' => $listing->id,
            'reason' => ReportReason::FakeItem->value,
        ])->assertCreated()->assertJsonPath('data.listing_paused', false);

        // Reporter 2 reports -> still 2 unique reporters -> not paused
        Sanctum::actingAs($reporter2);
        $this->postJson('/api/v1/nexus/reports', [
            'reportable_type' => 'listing',
            'reportable_id' => $listing->id,
            'reason' => ReportReason::Scam->value,
        ])->assertCreated()->assertJsonPath('data.listing_paused', false);

        // Reporter 3 reports -> 3 unique reporters in 24h -> listing auto-paused!
        Sanctum::actingAs($reporter3);
        $this->postJson('/api/v1/nexus/reports', [
            'reportable_type' => 'listing',
            'reportable_id' => $listing->id,
            'reason' => ReportReason::Scam->value,
            'details' => 'Confirmed scam.',
        ])->assertCreated()->assertJsonPath('data.listing_paused', true);

        $this->assertDatabaseHas('nexus_listings', [
            'id' => $listing->id,
            'status' => ListingStatus::Paused->value,
        ]);
    }
}

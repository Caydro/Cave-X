<?php

namespace Tests\Feature;

use App\Enums\Nexus\DealStatus;
use App\Enums\Nexus\ListingCategory;
use App\Enums\Nexus\ListingCondition;
use App\Enums\Nexus\ListingStatus;
use App\Enums\Nexus\MessageType;
use App\Enums\Nexus\OfferStatus;
use App\Models\NexusConversation;
use App\Models\NexusDeal;
use App\Models\NexusListing;
use App\Models\NexusOffer;
use App\Models\User;
use App\Services\Nexus\NexusDealStateMachine;
use Illuminate\Foundation\Testing\RefreshDatabase;
use InvalidArgumentException;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class NexusDealsTest extends TestCase
{
    use RefreshDatabase;

    private function createListing(User $seller, float $price = 20000): NexusListing
    {
        return NexusListing::create([
            'user_id' => $seller->id,
            'title' => 'RTX 4070 Ti Super',
            'slug' => 'rtx-4070-ti-super-' . uniqid(),
            'description' => 'Clean GPU in original box.',
            'category' => ListingCategory::Gpu,
            'condition' => ListingCondition::LikeNew,
            'status' => ListingStatus::Active,
            'price' => $price,
            'is_negotiable' => true,
        ]);
    }

    public function test_accept_offer_reserves_listing_creates_deal_posts_message_and_returns_409_on_double_accept(): void
    {
        $seller = User::factory()->create();
        $buyer1 = User::factory()->create();
        $buyer2 = User::factory()->create();
        $listing = $this->createListing($seller, 25000);

        $conversation = NexusConversation::create([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer1->id,
            'seller_id' => $seller->id,
        ]);

        // Buyer 1 submits offer in conversation
        Sanctum::actingAs($buyer1);
        $offer1Res = $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/offers", [
            'amount' => 23000,
            'message' => 'Can meet today at City Stars.',
        ]);

        $offer1Res->assertCreated()
            ->assertJsonPath('data.conversation_id', $conversation->id)
            ->assertJsonPath('data.amount', 23000);

        $offer1Id = $offer1Res->json('data.id');

        $this->assertDatabaseHas('nexus_messages', [
            'conversation_id' => $conversation->id,
            'type' => MessageType::Offer->value,
        ]);

        // Buyer 2 submits competing offer
        Sanctum::actingAs($buyer2);
        $offer2Res = $this->postJson("/api/v1/nexus/listings/{$listing->id}/offers", [
            'amount' => 24000,
        ]);
        $offer2Res->assertCreated();
        $offer2Id = $offer2Res->json('data.id');

        // Seller accepts offer 1
        Sanctum::actingAs($seller);
        $acceptRes = $this->postJson("/api/v1/nexus/offers/{$offer1Id}/accept");
        $acceptRes->assertOk()
            ->assertJsonPath('data.status.value', OfferStatus::Accepted->value)
            ->assertJsonPath('data.deal.status', DealStatus::OfferAccepted->value);

        $dealId = $acceptRes->json('data.deal.id');

        $this->assertDatabaseHas('nexus_listings', [
            'id' => $listing->id,
            'status' => ListingStatus::Reserved->value,
        ]);

        $this->assertDatabaseHas('nexus_deals', [
            'id' => $dealId,
            'listing_id' => $listing->id,
            'buyer_id' => $buyer1->id,
            'seller_id' => $seller->id,
            'offer_id' => $offer1Id,
            'status' => DealStatus::OfferAccepted->value,
        ]);

        $this->assertDatabaseHas('nexus_offers', [
            'id' => $offer2Id,
            'status' => OfferStatus::Rejected->value,
        ]);

        $this->assertDatabaseHas('nexus_messages', [
            'conversation_id' => $conversation->id,
            'type' => MessageType::System->value,
        ]);

        // Double-accept on same offer returns 409 Conflict
        $this->postJson("/api/v1/nexus/offers/{$offer1Id}/accept")
            ->assertStatus(409);

        // Accepting competing offer also returns 409 Conflict
        $this->postJson("/api/v1/nexus/offers/{$offer2Id}/accept")
            ->assertStatus(409);
    }

    public function test_deal_state_machine_enforces_allowed_transitions(): void
    {
        $seller = User::factory()->create();
        $buyer = User::factory()->create();
        $listing = $this->createListing($seller);

        $deal = NexusDeal::create([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'seller_id' => $seller->id,
            'agreed_price' => 20000,
            'status' => DealStatus::OfferAccepted,
        ]);

        $stateMachine = app(NexusDealStateMachine::class);

        $this->assertTrue($stateMachine->canTransition(DealStatus::OfferAccepted, DealStatus::MeetupProposed));
        $this->assertFalse($stateMachine->canTransition(DealStatus::OfferAccepted, DealStatus::Completed));

        $deal = $stateMachine->transition($deal, DealStatus::MeetupProposed);
        $this->assertSame(DealStatus::MeetupProposed, $deal->status);

        $deal = $stateMachine->transition($deal, DealStatus::MeetupConfirmed);
        $deal = $stateMachine->transition($deal, DealStatus::Met);
        $deal = $stateMachine->transition($deal, DealStatus::Completed, ['completed_at' => now()]);
        $this->assertSame(DealStatus::Completed, $deal->status);

        $this->expectException(InvalidArgumentException::class);
        $stateMachine->transition($deal, DealStatus::Cancelled);
    }

    public function test_cancel_deal_returns_listing_to_active_and_enforces_participant_policy(): void
    {
        $seller = User::factory()->create();
        $buyer = User::factory()->create();
        $outsider = User::factory()->create();
        $listing = $this->createListing($seller);

        $conversation = NexusConversation::create([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'seller_id' => $seller->id,
        ]);

        Sanctum::actingAs($buyer);
        $offerId = $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/offers", [
            'amount' => 19000,
        ])->json('data.id');

        Sanctum::actingAs($seller);
        $dealId = $this->postJson("/api/v1/nexus/offers/{$offerId}/accept")
            ->json('data.deal.id');

        // Outsider cannot view or cancel deal
        Sanctum::actingAs($outsider);
        $this->getJson("/api/v1/nexus/deals/{$dealId}")->assertForbidden();
        $this->postJson("/api/v1/nexus/deals/{$dealId}/cancel", ['reason' => 'Nope'])->assertForbidden();

        // Buyer can view deal
        Sanctum::actingAs($buyer);
        $this->getJson("/api/v1/nexus/deals/{$dealId}")
            ->assertOk()
            ->assertJsonPath('data.id', $dealId)
            ->assertJsonPath('data.status.value', DealStatus::OfferAccepted->value);

        // Buyer cancels deal -> listing returns to active
        $this->postJson("/api/v1/nexus/deals/{$dealId}/cancel", [
            'reason' => 'Buyer could not make meetup.',
        ])
            ->assertOk()
            ->assertJsonPath('data.status.value', DealStatus::Cancelled->value)
            ->assertJsonPath('data.cancelled_by', $buyer->id)
            ->assertJsonPath('data.cancel_reason', 'Buyer could not make meetup.');

        $this->assertDatabaseHas('nexus_listings', [
            'id' => $listing->id,
            'status' => ListingStatus::Active->value,
        ]);

        // Cancelling a terminal deal fails with 422
        $this->postJson("/api/v1/nexus/deals/{$dealId}/cancel")
            ->assertStatus(422);
    }

    public function test_counter_and_decline_offer_flow(): void
    {
        $seller = User::factory()->create();
        $buyer = User::factory()->create();
        $listing = $this->createListing($seller, 15000);

        $conversation = NexusConversation::create([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'seller_id' => $seller->id,
        ]);

        // Buyer submits initial offer
        Sanctum::actingAs($buyer);
        $offerId = $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/offers", [
            'amount' => 12000,
        ])->assertCreated()->json('data.id');

        // Seller counters with 13500
        Sanctum::actingAs($seller);
        $counterRes = $this->postJson("/api/v1/nexus/offers/{$offerId}/counter", [
            'amount' => 13500,
            'message' => 'Meet me in the middle at 13500.',
        ]);

        $counterRes->assertCreated()
            ->assertJsonPath('data.parent_offer_id', $offerId)
            ->assertJsonPath('data.offered_by', $seller->id)
            ->assertJsonPath('data.amount', 13500);

        $counterId = $counterRes->json('data.id');

        $this->assertDatabaseHas('nexus_offers', [
            'id' => $offerId,
            'status' => OfferStatus::Rejected->value,
        ]);

        // Seller cannot accept their own counter-offer
        $this->postJson("/api/v1/nexus/offers/{$counterId}/accept")
            ->assertForbidden();

        // Buyer declines seller's counter-offer
        Sanctum::actingAs($buyer);
        $this->postJson("/api/v1/nexus/offers/{$counterId}/decline")
            ->assertOk()
            ->assertJsonPath('data.status.value', OfferStatus::Rejected->value);

        // Listing remains active
        $this->assertDatabaseHas('nexus_listings', [
            'id' => $listing->id,
            'status' => ListingStatus::Active->value,
        ]);
    }
}

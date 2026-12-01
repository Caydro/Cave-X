<?php

namespace Tests\Feature;

use App\Enums\Nexus\ListingCategory;
use App\Enums\Nexus\ListingCondition;
use App\Enums\Nexus\ListingStatus;
use App\Events\Nexus\MessageSent;
use App\Models\NexusConversation;
use App\Models\NexusListing;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class NexusChatTest extends TestCase
{
    use RefreshDatabase;

    private function createListing(User $seller): NexusListing
    {
        return NexusListing::create([
            'user_id' => $seller->id,
            'title' => 'RTX 4070 Super Gaming OC',
            'slug' => 'rtx-4070-super-'.Str::random(6),
            'description' => 'Clean GPU with original box.',
            'category' => ListingCategory::Gpu,
            'condition' => ListingCondition::LikeNew,
            'status' => ListingStatus::Active,
            'price' => 32000,
            'city' => 'Maadi',
            'governorate' => 'Cairo',
        ]);
    }

    public function test_idempotent_conversation_create_or_get_and_self_chat_blocked(): void
    {
        $seller = User::factory()->create();
        $buyer = User::factory()->create();
        $listing = $this->createListing($seller);

        // Seller cannot start conversation on own listing
        Sanctum::actingAs($seller);
        $this->postJson('/api/v1/nexus/conversations', ['listing_id' => $listing->id])
            ->assertStatus(422)
            ->assertJsonPath('success', false);

        // Buyer creates conversation
        Sanctum::actingAs($buyer);
        $first = $this->postJson('/api/v1/nexus/conversations', ['listing_id' => $listing->id]);
        $first->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.buyer_id', $buyer->id)
            ->assertJsonPath('data.seller_id', $seller->id)
            ->assertJsonPath('data.role', 'buying');

        $conversationId = $first->json('data.id');

        // Second call returns the exact same conversation idempotently
        $second = $this->postJson('/api/v1/nexus/conversations', ['listing_id' => $listing->id]);
        $second->assertOk()
            ->assertJsonPath('data.id', $conversationId);

        $this->assertDatabaseCount('nexus_conversations', 1);
    }

    public function test_non_participant_cannot_access_conversation_or_messages(): void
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

        Sanctum::actingAs($outsider);

        $this->getJson("/api/v1/nexus/conversations/{$conversation->id}")->assertForbidden();
        $this->getJson("/api/v1/nexus/conversations/{$conversation->id}/messages")->assertForbidden();
        $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/messages", [
            'client_uuid' => (string) Str::uuid(),
            'body' => 'Hello',
        ])->assertForbidden();
        $this->patchJson("/api/v1/nexus/conversations/{$conversation->id}/read")->assertForbidden();
        $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/typing")->assertForbidden();
    }

    public function test_send_message_client_uuid_idempotency_and_broadcast(): void
    {
        Event::fake([MessageSent::class]);

        $seller = User::factory()->create();
        $buyer = User::factory()->create();
        $listing = $this->createListing($seller);

        $conversation = NexusConversation::create([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'seller_id' => $seller->id,
        ]);

        $uuid = (string) Str::uuid();
        Sanctum::actingAs($buyer);

        $first = $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/messages", [
            'client_uuid' => $uuid,
            'type' => 'text',
            'body' => 'Is this still available?',
        ]);

        $first->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.client_uuid', $uuid)
            ->assertJsonPath('data.body', 'Is this still available?')
            ->assertJsonPath('data.has_scam_warning', false);

        // Duplicate send with same client_uuid returns 200 and does not duplicate
        $duplicate = $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/messages", [
            'client_uuid' => $uuid,
            'type' => 'text',
            'body' => 'Is this still available?',
        ]);

        $duplicate->assertOk()
            ->assertJsonPath('data.id', $first->json('data.id'));

        $this->assertDatabaseCount('nexus_messages', 1);
        Event::assertDispatchedTimes(MessageSent::class, 1);
    }

    public function test_cursor_pagination_before_id_and_after_id(): void
    {
        $seller = User::factory()->create();
        $buyer = User::factory()->create();
        $listing = $this->createListing($seller);

        $conversation = NexusConversation::create([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'seller_id' => $seller->id,
        ]);

        Sanctum::actingAs($buyer);
        $ids = [];
        for ($i = 1; $i <= 5; $i++) {
            $res = $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/messages", [
                'client_uuid' => (string) Str::uuid(),
                'body' => "Message {$i}",
            ]);
            $res->assertCreated();
            $ids[] = $res->json('data.id');
        }

        // Latest 2 messages
        $latest = $this->getJson("/api/v1/nexus/conversations/{$conversation->id}/messages?limit=2");
        $latest->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.id', $ids[3])
            ->assertJsonPath('data.1.id', $ids[4])
            ->assertJsonPath('meta.has_more', true);

        // Older messages before_id
        $older = $this->getJson("/api/v1/nexus/conversations/{$conversation->id}/messages?before_id={$ids[3]}&limit=2");
        $older->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.id', $ids[1])
            ->assertJsonPath('data.1.id', $ids[2])
            ->assertJsonPath('meta.has_more', true);

        // Resync newer messages after_id
        $newer = $this->getJson("/api/v1/nexus/conversations/{$conversation->id}/messages?after_id={$ids[2]}&limit=10");
        $newer->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.id', $ids[3])
            ->assertJsonPath('data.1.id', $ids[4])
            ->assertJsonPath('meta.has_more', false);
    }

    public function test_unread_counts_and_mark_read(): void
    {
        $seller = User::factory()->create();
        $buyer = User::factory()->create();
        $listing = $this->createListing($seller);

        $conversation = NexusConversation::create([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'seller_id' => $seller->id,
        ]);

        Sanctum::actingAs($buyer);
        $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/messages", [
            'client_uuid' => (string) Str::uuid(),
            'body' => 'Hi seller!',
        ])->assertCreated();

        $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/messages", [
            'client_uuid' => (string) Str::uuid(),
            'body' => 'Can we meet in Maadi?',
        ])->assertCreated();

        Sanctum::actingAs($seller);
        $this->getJson('/api/v1/nexus/conversations/unread-count')
            ->assertOk()
            ->assertJsonPath('data.total', 2)
            ->assertJsonPath('data.selling', 2)
            ->assertJsonPath('data.buying', 0);

        $this->patchJson("/api/v1/nexus/conversations/{$conversation->id}/read")
            ->assertOk()
            ->assertJsonPath('data.unread_count', 0);

        $this->getJson('/api/v1/nexus/conversations/unread-count')
            ->assertOk()
            ->assertJsonPath('data.total', 0);
    }

    public function test_scam_guard_flags_early_phone_whatsapp_and_off_platform_payments(): void
    {
        $seller = User::factory()->create();
        $buyer = User::factory()->create();
        $listing = $this->createListing($seller);

        $conversation = NexusConversation::create([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'seller_id' => $seller->id,
        ]);

        Sanctum::actingAs($buyer);

        // Message 1: phone number in first 3 messages -> flagged
        $m1 = $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/messages", [
            'client_uuid' => (string) Str::uuid(),
            'body' => 'Call me on 01012345678',
        ]);
        $m1->assertCreated()
            ->assertJsonPath('data.has_scam_warning', true)
            ->assertJsonPath('data.flags.0.code', 'early_contact_sharing');

        // Message 2: WhatsApp keyword in first 3 messages -> flagged
        $m2 = $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/messages", [
            'client_uuid' => (string) Str::uuid(),
            'body' => 'Message me on WhatsApp please',
        ]);
        $m2->assertCreated()
            ->assertJsonPath('data.has_scam_warning', true)
            ->assertJsonPath('data.flags.0.code', 'early_contact_sharing');

        // Message 3: clean message
        $m3 = $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/messages", [
            'client_uuid' => (string) Str::uuid(),
            'body' => 'Does it come with warranty?',
        ]);
        $m3->assertCreated()
            ->assertJsonPath('data.has_scam_warning', false);

        // Message 4: phone number after first 3 messages -> NOT flagged for early_contact_sharing
        $m4 = $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/messages", [
            'client_uuid' => (string) Str::uuid(),
            'body' => 'Okay great, my number is 01098765432 for meetup.',
        ]);
        $m4->assertCreated()
            ->assertJsonPath('data.has_scam_warning', false);

        // Message 5: off-platform payment keyword -> ALWAYS flagged
        $m5 = $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/messages", [
            'client_uuid' => (string) Str::uuid(),
            'body' => 'Send deposit via InstaPay to ipn.eg/user',
        ]);
        $m5->assertCreated()
            ->assertJsonPath('data.has_scam_warning', true)
            ->assertJsonPath('data.flags.0.code', 'off_platform_payment');
    }

    public function test_device_token_register_and_delete(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->postJson('/api/v1/devices', [
            'token' => 'fcm-token-12345',
            'platform' => 'android',
            'device_name' => 'Pixel 9',
        ])->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.platform', 'android');

        $this->assertDatabaseHas('device_tokens', [
            'user_id' => $user->id,
            'token' => 'fcm-token-12345',
        ]);

        $this->deleteJson('/api/v1/devices', [
            'token' => 'fcm-token-12345',
        ])->assertOk();

        $this->assertDatabaseMissing('device_tokens', [
            'user_id' => $user->id,
            'token' => 'fcm-token-12345',
        ]);
    }

    public function test_message_endpoint_is_rate_limited_to_30_per_minute(): void
    {
        $seller = User::factory()->create();
        $buyer = User::factory()->create();
        $listing = $this->createListing($seller);

        $conversation = NexusConversation::create([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'seller_id' => $seller->id,
        ]);

        Sanctum::actingAs($buyer);

        for ($i = 0; $i < 30; $i++) {
            $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/messages", [
                'client_uuid' => (string) Str::uuid(),
                'body' => "Msg {$i}",
            ])->assertCreated();
        }

        $this->postJson("/api/v1/nexus/conversations/{$conversation->id}/messages", [
            'client_uuid' => (string) Str::uuid(),
            'body' => 'Msg 31',
        ])->assertStatus(429);
    }
}

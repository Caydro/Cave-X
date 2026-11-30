<?php

namespace Tests\Feature;

use App\Models\Address;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AddressTest extends TestCase
{
    use RefreshDatabase;

    public function test_unauthenticated_user_cannot_access_addresses(): void
    {
        $this->getJson('/api/v1/addresses')->assertStatus(401);
    }

    public function test_user_can_create_address_and_first_address_is_default(): void
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user, 'sanctum')
            ->postJson('/api/v1/addresses', [
                'recipient_name' => 'Ahmed Saber',
                'phone' => '+201012345678',
                'street_address' => '90 North Street, New Cairo',
                'building_no' => '42',
                'floor_no' => '3',
                'apartment_no' => '12',
                'city' => 'New Cairo',
                'state_governorate' => 'Cairo',
                'postal_code' => '11835',
            ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Address saved successfully.',
            ])
            ->assertJsonPath('data.is_default', true)
            ->assertJsonPath('data.state_governorate', 'Cairo');

        $this->assertDatabaseHas('addresses', [
            'user_id' => $user->id,
            'recipient_name' => 'Ahmed Saber',
            'is_default' => 1,
        ]);
    }

    public function test_adding_new_default_address_unsets_previous_default(): void
    {
        $user = User::factory()->create();

        $addr1 = Address::create([
            'user_id' => $user->id,
            'recipient_name' => 'Home Cairo',
            'phone' => '+201011112222',
            'street_address' => 'Nasr City',
            'city' => 'Cairo',
            'state_governorate' => 'Cairo',
            'is_default' => true,
        ]);

        $response = $this->actingAs($user, 'sanctum')
            ->postJson('/api/v1/addresses', [
                'recipient_name' => 'Office Giza',
                'phone' => '+201033334444',
                'street_address' => 'Smart Village, Building B4',
                'city' => '6th of October',
                'state_governorate' => 'Giza',
                'is_default' => true,
            ]);

        $response->assertStatus(201)
            ->assertJsonPath('data.is_default', true);

        $this->assertFalse($addr1->fresh()->is_default);
    }

    public function test_can_update_and_delete_address(): void
    {
        $user = User::factory()->create();

        $address = Address::create([
            'user_id' => $user->id,
            'recipient_name' => 'Test Name',
            'phone' => '+201099998888',
            'street_address' => 'Street 1',
            'city' => 'Alexandria',
            'state_governorate' => 'Alexandria',
            'is_default' => true,
        ]);

        // Update
        $this->actingAs($user, 'sanctum')
            ->putJson("/api/v1/addresses/{$address->id}", [
                'street_address' => 'Corniche Road 44',
            ])
            ->assertStatus(200)
            ->assertJsonPath('data.street_address', 'Corniche Road 44');

        // Delete
        $this->actingAs($user, 'sanctum')
            ->deleteJson("/api/v1/addresses/{$address->id}")
            ->assertStatus(200);

        $this->assertDatabaseMissing('addresses', ['id' => $address->id]);
    }
}

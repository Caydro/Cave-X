<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\RolesAndPermissionsSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        // Seed Spatie roles
        $this->seed(RolesAndPermissionsSeeder::class);
    }

    public function test_user_can_register_successfully(): void
    {
        $response = $this->postJson('/api/v1/auth/register', [
            'name' => 'Tarek Builder',
            'email' => 'tarek@cavex.store',
            'phone' => '+201099887766',
            'password' => 'CaveXSecret123',
            'password_confirmation' => 'CaveXSecret123',
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Registration successful. Please verify your phone number.',
            ])
            ->assertJsonStructure([
                'data' => [
                    'user' => ['id', 'name', 'email', 'phone', 'status', 'roles'],
                    'token',
                    'token_type',
                ],
            ]);

        $this->assertDatabaseHas('users', [
            'email' => 'tarek@cavex.store',
            'phone' => '+201099887766',
        ]);
    }

    public function test_registration_validation_fails_on_duplicate_email(): void
    {
        User::create([
            'name' => 'Existing',
            'email' => 'existing@cavex.store',
            'phone' => '+201011111111',
            'password' => Hash::make('password123'),
        ]);

        $response = $this->postJson('/api/v1/auth/register', [
            'name' => 'Duplicate',
            'email' => 'existing@cavex.store',
            'phone' => '+201022222222',
            'password' => 'password123',
            'password_confirmation' => 'password123',
        ]);

        $response->assertStatus(422)
            ->assertJson([
                'success' => false,
                'message' => 'Validation failed',
            ]);
    }

    public function test_user_can_login_with_email(): void
    {
        $user = User::create([
            'name' => 'Valid User',
            'email' => 'valid@cavex.store',
            'phone' => '+201055555555',
            'password' => Hash::make('Password123!'),
            'status' => 'active',
        ]);

        $response = $this->postJson('/api/v1/auth/login', [
            'login' => 'valid@cavex.store',
            'password' => 'Password123!',
        ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Login successful',
            ])
            ->assertJsonStructure([
                'data' => [
                    'user' => ['id', 'email', 'name'],
                    'token',
                ],
            ]);
    }

    public function test_user_can_login_with_phone(): void
    {
        $user = User::create([
            'name' => 'Phone User',
            'email' => 'phone@cavex.store',
            'phone' => '+201077777777',
            'password' => Hash::make('Password123!'),
            'status' => 'active',
        ]);

        $response = $this->postJson('/api/v1/auth/login', [
            'login' => '+201077777777',
            'password' => 'Password123!',
        ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
            ]);
    }

    public function test_login_fails_with_invalid_credentials(): void
    {
        $response = $this->postJson('/api/v1/auth/login', [
            'login' => 'nonexistent@cavex.store',
            'password' => 'WrongPassword',
        ]);

        $response->assertStatus(422)
            ->assertJson([
                'success' => false,
                'message' => 'Validation failed',
            ]);
    }

    public function test_otp_send_and_verify_cycle(): void
    {
        $phone = '+201088888888';

        // 1. Send OTP
        $sendResponse = $this->postJson('/api/v1/auth/otp/send', [
            'identifier' => $phone,
            'purpose' => 'verification',
        ]);

        $sendResponse->assertStatus(200)
            ->assertJson(['success' => true]);

        // 2. Verify with correct testing code (123456)
        $verifyResponse = $this->postJson('/api/v1/auth/otp/verify', [
            'identifier' => $phone,
            'code' => '123456',
            'purpose' => 'verification',
        ]);

        $verifyResponse->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'verified' => true,
                    'identifier' => $phone,
                ],
            ]);

        // 3. Re-verify with same code should fail (OTP consumed)
        $reVerifyResponse = $this->postJson('/api/v1/auth/otp/verify', [
            'identifier' => $phone,
            'code' => '123456',
            'purpose' => 'verification',
        ]);

        $reVerifyResponse->assertStatus(422);
    }

    public function test_authenticated_user_can_access_profile_and_logout(): void
    {
        $user = User::create([
            'name' => 'Profile User',
            'email' => 'profile@cavex.store',
            'phone' => '+201099999999',
            'password' => Hash::make('Password123!'),
            'status' => 'active',
        ]);

        $token = $user->createToken('test_token')->plainTextToken;

        // Access /me
        $meResponse = $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/v1/auth/me');

        $meResponse->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'email' => 'profile@cavex.store',
                ],
            ]);

        // Logout
        $logoutResponse = $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/v1/auth/logout');

        $logoutResponse->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Logged out successfully',
            ]);

        // Clear in-memory auth state for the subsequent request
        $this->app['auth']->forgetGuards();

        // Accessing /me after logout should return 401
        $meAfterLogout = $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/v1/auth/me');

        $meAfterLogout->assertStatus(401);
    }

    public function test_user_can_permanently_delete_account_gdpr_store_compliance(): void
    {
        $user = User::create([
            'name' => 'Delete Me',
            'email' => 'deleteme@cavex.store',
            'phone' => '+201000000099',
            'password' => Hash::make('Password123!'),
            'status' => 'active',
        ]);

        $token = $user->createToken('test_token')->plainTextToken;

        $response = $this->withHeader('Authorization', "Bearer {$token}")
            ->deleteJson('/api/v1/auth/account');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Your account and personal data have been permanently deleted.',
            ]);

        // Assert user personal data is anonymized
        $freshUser = User::find($user->id);
        $this->assertEquals('deleted', $freshUser->status);
        $this->assertNull($freshUser->phone);
        $this->assertStringContainsString('deleted_', $freshUser->email);
        $this->assertNotNull($freshUser->deleted_at);
    }

    public function test_rate_limiter_throttles_excessive_auth_requests(): void
    {
        // 10 requests are allowed per minute on /api/v1/auth/*
        for ($i = 0; $i < 10; $i++) {
            $this->postJson('/api/v1/auth/login', [
                'login' => 'throttle@cavex.store',
                'password' => 'wrong',
            ]);
        }

        // The 11th request must receive 429 Too Many Requests
        $response = $this->postJson('/api/v1/auth/login', [
            'login' => 'throttle@cavex.store',
            'password' => 'wrong',
        ]);

        $response->assertStatus(429)
            ->assertJson([
                'success' => false,
                'message' => 'Too many requests. Please slow down.',
            ]);
    }
}

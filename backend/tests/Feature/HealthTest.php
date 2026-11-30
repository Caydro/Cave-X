<?php

namespace Tests\Feature;

use Tests\TestCase;

class HealthTest extends TestCase
{
    /**
     * Test health check endpoint returns 200 and standard envelope.
     */
    public function test_health_check_endpoint_returns_healthy(): void
    {
        $response = $this->getJson('/api/v1/health');

        $response->assertStatus(200)
            ->assertHeader('X-Content-Type-Options', 'nosniff')
            ->assertHeader('X-Frame-Options', 'DENY')
            ->assertJson([
                'success' => true,
                'message' => 'System operating normally',
            ])
            ->assertJsonStructure([
                'success',
                'message',
                'data' => [
                    'status',
                    'environment',
                    'version',
                    'server_time',
                    'services' => [
                        'database' => [
                            'status',
                            'latency_ms',
                        ],
                        'cache' => [
                            'status',
                        ],
                    ],
                ],
            ]);
    }

    /**
     * Test app configuration endpoint.
     */
    public function test_app_config_endpoint_returns_valid_config(): void
    {
        $response = $this->getJson('/api/v1/app-config');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'min_supported_version' => '1.0.0',
                    'latest_version' => '1.0.0',
                    'force_update' => false,
                    'vat_percentage' => 14,
                    'currency' => [
                        'code' => 'EGP',
                        'symbol' => 'EGP',
                        'minor_units' => 100,
                    ],
                ],
            ]);
    }

    /**
     * Test unauthenticated route returns standard 401 envelope.
     */
    public function test_unauthenticated_request_returns_standard_envelope(): void
    {
        $response = $this->getJson('/api/v1/auth/me');

        $response->assertStatus(401)
            ->assertJson([
                'success' => false,
                'message' => 'Unauthenticated',
                'data' => null,
            ]);
    }

    /**
     * Test 404 route returns standard envelope.
     */
    public function test_non_existent_route_returns_standard_404(): void
    {
        $response = $this->getJson('/api/v1/does-not-exist');

        $response->assertStatus(404)
            ->assertJson([
                'success' => false,
                'message' => 'Resource not found',
                'data' => null,
            ]);
    }
}

<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Throwable;

class HealthController extends Controller
{
    /**
     * System health check endpoint.
     */
    public function health(): JsonResponse
    {
        $dbStatus = 'disconnected';
        $dbLatencyMs = null;

        try {
            $start = microtime(true);
            DB::connection()->getPdo();
            $dbLatencyMs = round((microtime(true) - $start) * 1000, 2);
            $dbStatus = 'connected';
        } catch (Throwable $e) {
            $dbStatus = 'error: '.$e->getMessage();
        }

        $cacheStatus = 'disconnected';
        try {
            Cache::put('health_ping', true, 10);
            $cacheStatus = Cache::get('health_ping') ? 'connected' : 'unavailable';
        } catch (Throwable $e) {
            $cacheStatus = 'error: '.$e->getMessage();
        }

        $isHealthy = ($dbStatus === 'connected');

        return ApiResponse::success(
            data: [
                'status' => $isHealthy ? 'healthy' : 'degraded',
                'environment' => app()->environment(),
                'version' => config('app.version', '1.0.0'),
                'server_time' => now()->toISOString(),
                'services' => [
                    'database' => [
                        'status' => $dbStatus,
                        'latency_ms' => $dbLatencyMs,
                    ],
                    'cache' => [
                        'status' => $cacheStatus,
                    ],
                ],
            ],
            message: $isHealthy ? 'System operating normally' : 'System degraded',
            code: $isHealthy ? 200 : 503
        );
    }

    /**
     * Mobile App Configuration & Version Control.
     */
    public function appConfig(): JsonResponse
    {
        return ApiResponse::success(
            data: [
                'min_supported_version' => '1.0.0',
                'latest_version' => '1.0.0',
                'force_update' => false,
                'maintenance_mode' => app()->isDownForMaintenance(),
                'currency' => [
                    'code' => 'EGP',
                    'symbol' => 'EGP',
                    'minor_units' => 100, // 1 EGP = 100 Piastres
                ],
                'vat_percentage' => 14,
                'server_time' => now()->toISOString(),
                'store_urls' => [
                    'android' => 'https://play.google.com/store/apps/details?id=com.cavex.app',
                    'ios' => 'https://apps.apple.com/app/id000000000',
                ],
            ],
            message: 'App configuration retrieved successfully'
        );
    }
}

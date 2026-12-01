<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

class AdminDatabaseController extends Controller
{
    /**
     * Tables cleared during a demo/transactional database reset.
     * Preserves users (including admin@cavex.store), roles/permissions, and safe_meetup_spots.
     *
     * @var array<int, string>
     */
    private const RESET_TABLES = [
        'nexus_reviews',
        'nexus_meetups',
        'nexus_deals',
        'nexus_messages',
        'nexus_offers',
        'nexus_conversations',
        'nexus_listing_bookmarks',
        'nexus_reports',
        'nexus_blocks',
        'nexus_listings',
        'order_status_history',
        'payments',
        'order_items',
        'orders',
        'cart_items',
        'carts',
        'saved_build_items',
        'saved_builds',
        'wishlists',
        'compare_items',
        'addresses',
        'notifications',
        'inventories',
        'product_attributes',
        'product_images',
        'product_variants',
        'products',
        'categories',
        'brands',
    ];

    /**
     * Truncate all demo and transactional tables while preserving roles, permissions, and admin@cavex.store.
     * POST /api/v1/admin/database/reset
     */
    public function reset(Request $request): JsonResponse
    {
        $user = $request->user();

        if (! $user || (! $user->hasRole('admin') && ! config('app.debug'))) {
            return ApiResponse::error('Forbidden. Admin role required.', 403);
        }

        $truncated = [];

        Schema::disableForeignKeyConstraints();

        try {
            foreach (self::RESET_TABLES as $table) {
                if (Schema::hasTable($table)) {
                    DB::table($table)->truncate();
                    $truncated[] = $table;
                }
            }
        } finally {
            Schema::enableForeignKeyConstraints();
        }

        return ApiResponse::success([
            'truncated_tables' => $truncated,
        ], 'Database reset successfully.');
    }
}

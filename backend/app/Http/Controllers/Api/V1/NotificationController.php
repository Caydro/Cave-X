<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    /**
     * List user notifications with unread count.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $perPage = min(50, max(1, (int) $request->input('per_page', 15)));

        $notifications = $user->notifications()->paginate($perPage);
        $unreadCount = $user->unreadNotifications()->count();

        $formatted = collect($notifications->items())->map(function ($n) {
            return [
                'id' => $n->id,
                'type' => class_basename($n->type),
                'title' => $n->data['title'] ?? 'Hardware Alert',
                'body' => $n->data['body'] ?? ($n->data['message'] ?? ''),
                'icon' => $n->data['icon'] ?? 'notifications',
                'action_url' => $n->data['action_url'] ?? null,
                'data' => $n->data,
                'read_at' => $n->read_at?->toIso8601String(),
                'is_read' => $n->read_at !== null,
                'created_at' => $n->created_at->toIso8601String(),
            ];
        });

        return ApiResponse::success(
            $formatted,
            'Notifications retrieved successfully.',
            200,
            [
                'unread_count' => $unreadCount,
                'current_page' => $notifications->currentPage(),
                'last_page' => $notifications->lastPage(),
                'total' => $notifications->total(),
            ]
        );
    }

    /**
     * Mark a specific notification as read.
     */
    public function markAsRead(Request $request, string $id): JsonResponse
    {
        $user = $request->user();
        $notification = $user->notifications()->where('id', $id)->firstOrFail();
        $notification->markAsRead();

        return ApiResponse::success(
            ['id' => $id, 'unread_count' => $user->unreadNotifications()->count()],
            'Notification marked as read.'
        );
    }

    /**
     * Mark all notifications as read for current user.
     */
    public function markAllAsRead(Request $request): JsonResponse
    {
        $user = $request->user();
        $user->unreadNotifications->markAsRead();

        return ApiResponse::success(
            ['unread_count' => 0],
            'All notifications marked as read.'
        );
    }
}

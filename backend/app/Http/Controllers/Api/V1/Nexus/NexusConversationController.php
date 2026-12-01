<?php

namespace App\Http\Controllers\Api\V1\Nexus;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Nexus\StoreConversationRequest;
use App\Http\Resources\Api\V1\Nexus\NexusConversationResource;
use App\Models\NexusConversation;
use App\Models\NexusListing;
use App\Services\Nexus\NexusChatService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class NexusConversationController extends Controller
{
    public function __construct(
        private readonly NexusChatService $chatService
    ) {}

    public function index(Request $request): JsonResponse
    {
        $role = $request->input('role');
        if ($role !== null && ! in_array($role, ['buying', 'selling'], true)) {
            $role = null;
        }

        $paginator = $this->chatService->listConversations(
            $request->user(),
            $role,
            (int) $request->input('per_page', 20)
        );

        return ApiResponse::success(
            NexusConversationResource::collection($paginator->items()),
            'Conversations retrieved successfully.',
            200,
            [
                'current_page' => $paginator->currentPage(),
                'last_page' => $paginator->lastPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
            ]
        );
    }

    public function store(StoreConversationRequest $request): JsonResponse
    {
        $listing = NexusListing::query()->findOrFail($request->validated('listing_id'));
        $conversation = $this->chatService->getOrCreateConversation($request->user(), $listing);

        $status = $conversation->wasRecentlyCreated ? 201 : 200;

        return ApiResponse::success(
            new NexusConversationResource($conversation),
            $conversation->wasRecentlyCreated
                ? 'Conversation created successfully.'
                : 'Conversation retrieved successfully.',
            $status
        );
    }

    public function show(NexusConversation $conversation): JsonResponse
    {
        Gate::authorize('view', $conversation);

        $conversation->load([
            'listing:id,user_id,title,slug,price,status,images',
            'buyer:id,name',
            'seller:id,name',
            'lastMessage.sender:id,name',
        ]);

        return ApiResponse::success(new NexusConversationResource($conversation));
    }

    public function unreadCount(Request $request): JsonResponse
    {
        return ApiResponse::success(
            $this->chatService->getUnreadCounts($request->user()),
            'Unread counts retrieved successfully.'
        );
    }

    public function markRead(Request $request, NexusConversation $conversation): JsonResponse
    {
        Gate::authorize('markRead', $conversation);

        $updated = $this->chatService->markAsRead($conversation, $request->user());

        return ApiResponse::success(
            new NexusConversationResource($updated),
            'Conversation marked as read.'
        );
    }

    public function typing(Request $request, NexusConversation $conversation): JsonResponse
    {
        Gate::authorize('typing', $conversation);

        $validated = $request->validate([
            'is_typing' => ['sometimes', 'boolean'],
        ]);

        return ApiResponse::success([
            'conversation_id' => $conversation->id,
            'user_id' => $request->user()->id,
            'is_typing' => (bool) ($validated['is_typing'] ?? true),
        ]);
    }
}

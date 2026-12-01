<?php

namespace App\Http\Controllers\Api\V1\Nexus;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Nexus\StoreMessageRequest;
use App\Http\Resources\Api\V1\Nexus\NexusMessageResource;
use App\Models\NexusConversation;
use App\Services\Nexus\NexusChatService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class NexusMessageController extends Controller
{
    public function __construct(
        private readonly NexusChatService $chatService
    ) {}

    public function index(Request $request, NexusConversation $conversation): JsonResponse
    {
        Gate::authorize('view', $conversation);

        $beforeId = $request->filled('before_id') ? (int) $request->input('before_id') : null;
        $afterId = $request->filled('after_id') ? (int) $request->input('after_id') : null;
        $limit = (int) $request->input('limit', 30);

        $result = $this->chatService->getMessages($conversation, $beforeId, $afterId, $limit);

        return ApiResponse::success(
            NexusMessageResource::collection($result['messages']),
            'Messages retrieved successfully.',
            200,
            $result['meta']
        );
    }

    public function store(StoreMessageRequest $request, NexusConversation $conversation): JsonResponse
    {
        Gate::authorize('sendMessage', $conversation);

        $result = $this->chatService->sendMessage(
            $conversation,
            $request->user(),
            $request->validated()
        );

        return ApiResponse::success(
            new NexusMessageResource($result['message']),
            $result['created'] ? 'Message sent successfully.' : 'Message already processed.',
            $result['created'] ? 201 : 200
        );
    }
}

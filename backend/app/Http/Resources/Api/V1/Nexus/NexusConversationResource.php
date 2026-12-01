<?php

namespace App\Http\Resources\Api\V1\Nexus;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class NexusConversationResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $authUserId = $request->user()?->id;

        return [
            'id' => $this->id,
            'listing_id' => $this->listing_id,
            'buyer_id' => $this->buyer_id,
            'seller_id' => $this->seller_id,
            'role' => $authUserId ? ($this->buyer_id === $authUserId ? 'buying' : 'selling') : null,
            'unread_count' => $authUserId ? $this->unreadCountFor($authUserId) : 0,
            'buyer_last_read_at' => $this->buyer_last_read_at?->toIso8601String(),
            'seller_last_read_at' => $this->seller_last_read_at?->toIso8601String(),
            'last_message_at' => $this->last_message_at?->toIso8601String(),
            'listing' => $this->whenLoaded('listing', fn () => [
                'id' => $this->listing->id,
                'title' => $this->listing->title,
                'slug' => $this->listing->slug,
                'price' => (float) $this->listing->price,
                'status' => $this->listing->status?->value,
                'images' => $this->listing->images ?? [],
            ]),
            'buyer' => $this->whenLoaded('buyer', fn () => [
                'id' => $this->buyer->id,
                'name' => $this->buyer->name,
            ]),
            'seller' => $this->whenLoaded('seller', fn () => [
                'id' => $this->seller->id,
                'name' => $this->seller->name,
            ]),
            'last_message' => $this->whenLoaded('lastMessage', fn () => $this->lastMessage
                ? new NexusMessageResource($this->lastMessage)
                : null),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}

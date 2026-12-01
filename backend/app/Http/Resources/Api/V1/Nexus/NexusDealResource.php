<?php

namespace App\Http\Resources\Api\V1\Nexus;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class NexusDealResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'listing_id' => $this->listing_id,
            'buyer_id' => $this->buyer_id,
            'seller_id' => $this->seller_id,
            'offer_id' => $this->offer_id,
            'agreed_price' => (float) $this->agreed_price,
            'status' => [
                'value' => $this->status->value,
                'label' => $this->status->label(),
            ],
            'handshake_expires_at' => $this->handshake_expires_at?->toIso8601String(),
            'handshake_attempts' => (int) $this->handshake_attempts,
            'completed_at' => $this->completed_at?->toIso8601String(),
            'cancelled_by' => $this->cancelled_by,
            'cancel_reason' => $this->cancel_reason,
            'listing' => $this->whenLoaded('listing', fn () => [
                'id' => $this->listing->id,
                'title' => $this->listing->title,
                'slug' => $this->listing->slug,
                'price' => (float) $this->listing->price,
                'status' => $this->listing->status->value,
            ]),
            'buyer' => $this->whenLoaded('buyer', fn () => [
                'id' => $this->buyer->id,
                'name' => $this->buyer->name,
            ]),
            'seller' => $this->whenLoaded('seller', fn () => [
                'id' => $this->seller->id,
                'name' => $this->seller->name,
            ]),
            'active_meetup' => new NexusMeetupResource($this->whenLoaded('activeMeetup')),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}

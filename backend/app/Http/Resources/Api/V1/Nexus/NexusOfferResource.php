<?php

namespace App\Http\Resources\Api\V1\Nexus;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class NexusOfferResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'listing_id' => $this->listing_id,
            'conversation_id' => $this->conversation_id,
            'parent_offer_id' => $this->parent_offer_id,
            'offered_by' => $this->proposerId(),
            'amount' => (float) $this->amount,
            'message' => $this->message,
            'status' => [
                'value' => $this->status->value,
                'label' => $this->status->label(),
            ],
            'buyer' => $this->whenLoaded('buyer', fn () => [
                'id' => $this->buyer->id,
                'name' => $this->buyer->name,
            ]),
            'listing' => $this->whenLoaded('listing', fn () => [
                'id' => $this->listing->id,
                'title' => $this->listing->title,
                'slug' => $this->listing->slug,
                'price' => (float) $this->listing->price,
                'status' => $this->listing->status->value,
            ]),
            'deal' => $this->whenLoaded('deal', fn () => $this->deal ? [
                'id' => $this->deal->id,
                'status' => $this->deal->status->value,
                'agreed_price' => (float) $this->deal->agreed_price,
            ] : null),
            'responded_at' => $this->responded_at?->toIso8601String(),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}

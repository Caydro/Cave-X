<?php

namespace App\Http\Resources\Api\V1\Nexus;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class NexusMeetupResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'deal_id' => $this->deal_id,
            'proposed_by' => $this->proposed_by,
            'safe_spot_id' => $this->safe_spot_id,
            'place_name' => $this->place_name,
            'address' => $this->address,
            'lat' => (float) $this->lat,
            'lng' => (float) $this->lng,
            'scheduled_at' => $this->scheduled_at?->toIso8601String(),
            'note' => $this->note,
            'status' => [
                'value' => $this->status->value,
                'label' => $this->status->label(),
            ],
            'buyer_arrived_at' => $this->buyer_arrived_at?->toIso8601String(),
            'seller_arrived_at' => $this->seller_arrived_at?->toIso8601String(),
            'safe_spot' => $this->whenLoaded('safeSpot', fn () => new SafeMeetupSpotResource($this->safeSpot)),
            'proposer' => $this->whenLoaded('proposer', fn () => [
                'id' => $this->proposer->id,
                'name' => $this->proposer->name,
            ]),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}

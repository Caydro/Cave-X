<?php

namespace App\Http\Resources\Api\V1\Nexus;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class SafeMeetupSpotResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'address' => $this->address,
            'lat' => (float) $this->lat,
            'lng' => (float) $this->lng,
            'type' => $this->type,
            'opening_hours' => $this->opening_hours ?? [],
            'is_active' => (bool) $this->is_active,
        ];
    }
}

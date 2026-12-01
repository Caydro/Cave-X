<?php

namespace App\Http\Resources\Api\V1\Nexus;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class NexusListingResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'title' => $this->title,
            'slug' => $this->slug,
            'description' => $this->description,
            'category' => [
                'value' => $this->category->value,
                'label' => $this->category->label(),
            ],
            'condition' => [
                'value' => $this->condition->value,
                'label' => $this->condition->label(),
            ],
            'status' => [
                'value' => $this->status->value,
                'label' => $this->status->label(),
            ],
            'price' => (float) $this->price,
            'is_negotiable' => $this->is_negotiable,
            'city' => $this->city,
            'governorate' => $this->governorate,
            'specs' => $this->specs ?? [],
            'images' => $this->images ?? [],
            'views_count' => $this->views_count,
            'is_bookmarked' => $this->when(
                isset($this->is_bookmarked),
                fn () => (bool) $this->is_bookmarked
            ),
            'offers_count' => $this->whenCounted('offers'),
            'seller' => $this->whenLoaded('seller', fn () => [
                'id' => $this->seller->id,
                'name' => $this->seller->name,
            ]),
            'sold_at' => $this->sold_at?->toIso8601String(),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}

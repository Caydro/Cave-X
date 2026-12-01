<?php

namespace App\Http\Resources\Api\V1\Nexus;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class NexusMessageResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'conversation_id' => $this->conversation_id,
            'sender_id' => $this->sender_id,
            'client_uuid' => $this->client_uuid,
            'type' => [
                'value' => $this->type->value,
                'label' => $this->type->label(),
            ],
            'body' => $this->body,
            'metadata' => $this->metadata ?? [],
            'flags' => $this->flags ?? [],
            'has_scam_warning' => ! empty($this->flags),
            'read_at' => $this->read_at?->toIso8601String(),
            'sender' => $this->whenLoaded('sender', fn () => [
                'id' => $this->sender->id,
                'name' => $this->sender->name,
            ]),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}

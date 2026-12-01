<?php

namespace App\Http\Requests\Api\V1\Nexus;

use App\Enums\Nexus\MessageType;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreMessageRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'client_uuid' => ['required', 'uuid'],
            'type' => ['sometimes', 'string', Rule::enum(MessageType::class)],
            'body' => ['nullable', 'string', 'max:4000', 'required_without:metadata'],
            'metadata' => ['nullable', 'array'],
        ];
    }
}

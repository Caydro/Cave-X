<?php

namespace App\Http\Requests\Api\V1\Nexus;

use Illuminate\Foundation\Http\FormRequest;

class StoreOfferRequest extends FormRequest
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
            'amount' => ['required', 'numeric', 'min:1', 'max:9999999.99'],
            'message' => ['nullable', 'string', 'max:500'],
        ];
    }
}

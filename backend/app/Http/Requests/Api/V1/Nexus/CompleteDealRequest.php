<?php

namespace App\Http\Requests\Api\V1\Nexus;

use Illuminate\Foundation\Http\FormRequest;

class CompleteDealRequest extends FormRequest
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
            'code' => ['required', 'string', 'digits:4'],
        ];
    }
}

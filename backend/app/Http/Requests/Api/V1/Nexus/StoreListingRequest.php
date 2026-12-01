<?php

namespace App\Http\Requests\Api\V1\Nexus;

use App\Enums\Nexus\ListingCategory;
use App\Enums\Nexus\ListingCondition;
use App\Enums\Nexus\ListingStatus;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreListingRequest extends FormRequest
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
            'title' => ['required', 'string', 'min:5', 'max:160'],
            'description' => ['required', 'string', 'min:10', 'max:5000'],
            'category' => ['required', Rule::enum(ListingCategory::class)],
            'condition' => ['required', Rule::enum(ListingCondition::class)],
            'status' => ['sometimes', Rule::in([ListingStatus::Draft->value, ListingStatus::Active->value])],
            'price' => ['required', 'numeric', 'min:1', 'max:9999999.99'],
            'is_negotiable' => ['sometimes', 'boolean'],
            'city' => ['nullable', 'string', 'max:80'],
            'governorate' => ['nullable', 'string', 'max:80'],
            'specs' => ['nullable', 'array'],
            'images' => ['nullable', 'array', 'max:10'],
            'images.*' => ['string', 'max:500'],
        ];
    }
}

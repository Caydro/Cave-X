<?php

namespace App\Http\Requests\Api\V1\Nexus;

use Illuminate\Foundation\Http\FormRequest;

class StoreMeetupRequest extends FormRequest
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
            'safe_spot_id' => ['nullable', 'integer', 'exists:safe_meetup_spots,id'],
            'place_name' => ['required_without:safe_spot_id', 'string', 'max:255'],
            'address' => ['required_without:safe_spot_id', 'string', 'max:500'],
            'lat' => ['required_without:safe_spot_id', 'numeric', 'between:-90,90'],
            'lng' => ['required_without:safe_spot_id', 'numeric', 'between:-180,180'],
            'scheduled_at' => ['required', 'date', 'after:now', 'before_or_equal:' . now()->addDays(14)->toDateTimeString()],
            'note' => ['nullable', 'string', 'max:500'],
        ];
    }
}

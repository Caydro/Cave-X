<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Address;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AddressController extends Controller
{
    /**
     * List all shipping addresses for authenticated user.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $addresses = $user->addresses()->orderByDesc('is_default')->latest()->get();

        return ApiResponse::success($addresses, 'Addresses retrieved successfully.');
    }

    /**
     * Store a new shipping address.
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'recipient_name' => 'required|string|max:150',
            'phone' => 'required|string|max:25',
            'street_address' => 'required|string|max:255',
            'building_no' => 'nullable|string|max:50',
            'floor_no' => 'nullable|string|max:20',
            'apartment_no' => 'nullable|string|max:20',
            'city' => 'required|string|max:100',
            'state_governorate' => 'required|string|max:100',
            'postal_code' => 'nullable|string|max:20',
            'latitude' => 'nullable|numeric|between:-90,90',
            'longitude' => 'nullable|numeric|between:-180,180',
            'is_default' => 'nullable|boolean',
        ]);

        $user = $request->user();

        // If this is the user's first address, force default to true
        $isFirst = $user->addresses()->count() === 0;
        $isDefault = $isFirst || ($validated['is_default'] ?? false);

        if ($isDefault) {
            $user->addresses()->update(['is_default' => false]);
        }

        $address = $user->addresses()->create([
            ...$validated,
            'is_default' => $isDefault,
        ]);

        return ApiResponse::success($address, 'Address saved successfully.', 201);
    }

    /**
     * Update an existing address.
     */
    public function update(Request $request, int $id): JsonResponse
    {
        $user = $request->user();
        $address = $user->addresses()->findOrFail($id);

        $validated = $request->validate([
            'recipient_name' => 'sometimes|required|string|max:150',
            'phone' => 'sometimes|required|string|max:25',
            'street_address' => 'sometimes|required|string|max:255',
            'building_no' => 'nullable|string|max:50',
            'floor_no' => 'nullable|string|max:20',
            'apartment_no' => 'nullable|string|max:20',
            'city' => 'sometimes|required|string|max:100',
            'state_governorate' => 'sometimes|required|string|max:100',
            'postal_code' => 'nullable|string|max:20',
            'latitude' => 'nullable|numeric|between:-90,90',
            'longitude' => 'nullable|numeric|between:-180,180',
            'is_default' => 'nullable|boolean',
        ]);

        if (! empty($validated['is_default'])) {
            $user->addresses()->where('id', '!=', $address->id)->update(['is_default' => false]);
        }

        $address->update($validated);

        return ApiResponse::success($address, 'Address updated successfully.');
    }

    /**
     * Mark an address as the default shipping address.
     */
    public function setDefault(Request $request, int $id): JsonResponse
    {
        $user = $request->user();
        $address = $user->addresses()->findOrFail($id);

        $user->addresses()->update(['is_default' => false]);
        $address->update(['is_default' => true]);

        return ApiResponse::success($address, 'Default address updated.');
    }

    /**
     * Delete an address.
     */
    public function destroy(Request $request, int $id): JsonResponse
    {
        $user = $request->user();
        $address = $user->addresses()->findOrFail($id);
        $address->delete();

        return ApiResponse::success(null, 'Address deleted successfully.');
    }
}

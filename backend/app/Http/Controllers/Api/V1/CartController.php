<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Cart;
use App\Models\Product;
use App\Models\ProductVariant;
use App\Services\Order\PricingService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class CartController extends Controller
{
    public function __construct(
        protected PricingService $pricingService
    ) {}

    /**
     * Resolve the cart for the current user or guest.
     */
    protected function resolveCart(Request $request): Cart
    {
        $user = $request->user('sanctum');

        if ($user) {
            return Cart::firstOrCreate(['user_id' => $user->id]);
        }

        $guestId = $request->header('X-Guest-Id') ?: $request->input('guest_id');
        if (empty($guestId)) {
            $guestId = 'guest_'.Str::random(32);
        }

        return Cart::firstOrCreate(['guest_id' => $guestId]);
    }

    /**
     * Get the current cart with pricing breakdown.
     */
    public function index(Request $request): JsonResponse
    {
        $cart = $this->resolveCart($request);
        $pricing = $this->pricingService->calculateCart($cart);

        return ApiResponse::success($pricing);
    }

    /**
     * Add an item to the cart.
     */
    public function addItem(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'product_id' => 'required|exists:products,id',
            'variant_id' => 'nullable|exists:product_variants,id',
            'quantity' => 'required|integer|min:1|max:50',
            'guest_id' => 'nullable|string',
        ]);

        $product = Product::active()->findOrFail($validated['product_id']);
        $variant = null;

        if (! empty($validated['variant_id'])) {
            $variant = ProductVariant::where('product_id', $product->id)
                ->where('id', $validated['variant_id'])
                ->where('is_active', true)
                ->firstOrFail();
        }

        $cart = $this->resolveCart($request);

        // Check available stock
        $availableStock = $variant
            ? ($variant->inventory?->available_stock ?? 0)
            : ($product->inventory?->available_stock ?? 0);

        $cartItem = $cart->items()
            ->where('product_id', $product->id)
            ->where('variant_id', $variant?->id)
            ->first();

        $currentQty = $cartItem ? $cartItem->quantity : 0;
        $requestedQty = $validated['quantity'];
        $newQty = $currentQty + $requestedQty;

        if ($newQty > $availableStock) {
            return ApiResponse::error(
                "Requested quantity ({$newQty}) exceeds available stock ({$availableStock}).",
                422,
                ['available_stock' => $availableStock]
            );
        }

        if ($cartItem) {
            $cartItem->update(['quantity' => $newQty]);
        } else {
            $cart->items()->create([
                'product_id' => $product->id,
                'variant_id' => $variant?->id,
                'quantity' => $newQty,
            ]);
        }

        $pricing = $this->pricingService->calculateCart($cart->fresh());

        return ApiResponse::success($pricing, 'Item added to cart.');
    }

    /**
     * Update quantity of an item in the cart.
     */
    public function updateItem(Request $request, int $itemId): JsonResponse
    {
        $validated = $request->validate([
            'quantity' => 'required|integer|min:1|max:50',
        ]);

        $cart = $this->resolveCart($request);
        $cartItem = $cart->items()->where('id', $itemId)->first();

        if (! $cartItem) {
            return ApiResponse::error('Cart item not found.', 404);
        }

        $product = $cartItem->product;
        $variant = $cartItem->variant;

        $availableStock = $variant
            ? ($variant->inventory?->available_stock ?? 0)
            : ($product->inventory?->available_stock ?? 0);

        if ($validated['quantity'] > $availableStock) {
            return ApiResponse::error(
                "Requested quantity ({$validated['quantity']}) exceeds available stock ({$availableStock}).",
                422,
                ['available_stock' => $availableStock]
            );
        }

        $cartItem->update(['quantity' => $validated['quantity']]);
        $pricing = $this->pricingService->calculateCart($cart->fresh());

        return ApiResponse::success($pricing, 'Cart updated.');
    }

    /**
     * Remove an item from the cart.
     */
    public function removeItem(Request $request, int $itemId): JsonResponse
    {
        $cart = $this->resolveCart($request);
        $cart->items()->where('id', $itemId)->delete();

        $pricing = $this->pricingService->calculateCart($cart->fresh());

        return ApiResponse::success($pricing, 'Item removed from cart.');
    }

    /**
     * Clear all items from the cart.
     */
    public function clear(Request $request): JsonResponse
    {
        $cart = $this->resolveCart($request);
        $cart->items()->delete();

        $pricing = $this->pricingService->calculateCart($cart->fresh());

        return ApiResponse::success($pricing, 'Cart cleared.');
    }

    /**
     * Merge guest cart into authenticated user cart upon login.
     */
    public function merge(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'guest_id' => 'required|string',
        ]);

        $user = $request->user();
        if (! $user) {
            return ApiResponse::error('Unauthorized.', 401);
        }

        $guestCart = Cart::where('guest_id', $validated['guest_id'])->first();
        $userCart = Cart::firstOrCreate(['user_id' => $user->id]);

        if ($guestCart && $guestCart->id !== $userCart->id) {
            foreach ($guestCart->items as $guestItem) {
                $existingItem = $userCart->items()
                    ->where('product_id', $guestItem->product_id)
                    ->where('variant_id', $guestItem->variant_id)
                    ->first();

                $availableStock = $guestItem->variant
                    ? ($guestItem->variant->inventory?->available_stock ?? 0)
                    : ($guestItem->product->inventory?->available_stock ?? 0);

                if ($existingItem) {
                    $mergedQty = min($availableStock, $existingItem->quantity + $guestItem->quantity);
                    $existingItem->update(['quantity' => max(1, $mergedQty)]);
                } else {
                    $qty = min($availableStock, $guestItem->quantity);
                    if ($qty > 0) {
                        $userCart->items()->create([
                            'product_id' => $guestItem->product_id,
                            'variant_id' => $guestItem->variant_id,
                            'quantity' => $qty,
                        ]);
                    }
                }
            }

            $guestCart->items()->delete();
            $guestCart->delete();
        }

        $pricing = $this->pricingService->calculateCart($userCart->fresh());

        return ApiResponse::success($pricing, 'Guest cart merged successfully.');
    }
}

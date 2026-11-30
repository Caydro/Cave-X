<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Cart;
use App\Services\Order\OrderService;
use App\Services\Order\PricingService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CheckoutController extends Controller
{
    public function __construct(
        protected PricingService $pricingService,
        protected OrderService $orderService,
    ) {}

    /**
     * Get checkout summary: cart items, delivery methods, addresses and payment options.
     */
    public function summary(Request $request): JsonResponse
    {
        $user = $request->user();
        $cart = Cart::where('user_id', $user->id)
            ->with(['items.product.primaryImage', 'items.variant'])
            ->first();

        $pricing = $cart ? $this->pricingService->calculateCart($cart) : null;
        $addresses = $user->addresses()->orderByDesc('is_default')->get();
        $defaultAddress = $addresses->firstWhere('is_default', true) ?? $addresses->first();

        $deliveryMethods = [
            [
                'id' => 'standard',
                'name_en' => 'Standard Courier Delivery',
                'name_ar' => 'شحن قياسي عبر مندوب',
                'est_delivery' => '2-3 Business Days',
            ],
            [
                'id' => 'express',
                'name_en' => 'Express Delivery (Cairo & Giza)',
                'name_ar' => 'توصيل سريع نفس اليوم',
                'est_delivery' => 'Within 24 Hours',
            ],
            [
                'id' => 'store_pickup',
                'name_en' => 'Store Pickup (Mall of Arabia Flagship)',
                'name_ar' => 'استلام من متجر مول العرب',
                'est_delivery' => 'Ready for Pickup Today',
            ],
        ];

        $paymentMethods = [
            [
                'id' => 'card',
                'name_en' => 'Credit / Debit Card (Visa, Mastercard, Meeza)',
                'name_ar' => 'بطاقة ائتمان / ميزة / كارت بنكي',
                'gateway' => 'paymob',
                'icon' => 'credit_card',
            ],
            [
                'id' => 'cod',
                'name_en' => 'Cash on Delivery (COD)',
                'name_ar' => 'الدفع نقداً عند الاستلام',
                'gateway' => 'cod',
                'icon' => 'payments',
            ],
            [
                'id' => 'wallet',
                'name_en' => 'Mobile Wallets & InstaPay',
                'name_ar' => 'المحافظ الإلكترونية وإنستاباي',
                'gateway' => 'paymob',
                'icon' => 'account_balance_wallet',
            ],
        ];

        return ApiResponse::success([
            'cart' => $pricing,
            'addresses' => $addresses,
            'default_address' => $defaultAddress,
            'delivery_methods' => $deliveryMethods,
            'payment_methods' => $paymentMethods,
        ]);
    }

    /**
     * Place order and process initial payment.
     */
    public function process(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'address_id' => 'required|integer|exists:addresses,id',
            'delivery_method' => 'required|in:standard,express,store_pickup',
            'payment_method' => 'required|in:card,cod,paymob,wallet',
            'notes' => 'nullable|string|max:500',
            'payment_payload' => 'nullable|array',
        ]);

        $idempotencyKey = $request->header('Idempotency-Key') ?: $request->input('idempotency_key');

        $order = $this->orderService->createOrderFromCart(
            user: $request->user(),
            addressId: $validated['address_id'],
            deliveryMethod: $validated['delivery_method'],
            paymentMethod: $validated['payment_method'],
            notes: $validated['notes'] ?? null,
            idempotencyKey: $idempotencyKey,
            paymentPayload: $validated['payment_payload'] ?? [],
        );

        return ApiResponse::success($order, 'Order placed successfully.', 201);
    }
}

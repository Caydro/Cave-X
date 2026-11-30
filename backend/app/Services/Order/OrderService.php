<?php

namespace App\Services\Order;

use App\Models\Address;
use App\Models\Cart;
use App\Models\Inventory;
use App\Models\Order;
use App\Models\OrderStatusHistory;
use App\Models\User;
use App\Notifications\OrderStatusUpdatedNotification;
use App\Services\Payment\PaymentService;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class OrderService
{
    public function __construct(
        protected PricingService $pricingService,
        protected PaymentService $paymentService,
    ) {}

    /**
     * Create an order from the user's active cart with pessimistic inventory reservation.
     *
     * @throws ValidationException
     */
    public function createOrderFromCart(
        User $user,
        int $addressId,
        string $deliveryMethod,
        string $paymentMethod,
        ?string $notes = null,
        ?string $idempotencyKey = null,
        array $paymentPayload = []
    ): Order {
        return DB::transaction(function () use (
            $user,
            $addressId,
            $deliveryMethod,
            $paymentMethod,
            $notes,
            $idempotencyKey,
            $paymentPayload
        ) {
            // 1. Idempotency Check
            if (! empty($idempotencyKey)) {
                $existing = Order::where('idempotency_key', $idempotencyKey)->first();
                if ($existing) {
                    return $existing->load(['items', 'address', 'latestPayment', 'statusHistory']);
                }
            }

            // 2. Validate Address
            $address = Address::where('user_id', $user->id)->find($addressId);
            if (! $address) {
                throw ValidationException::withMessages([
                    'address_id' => 'The selected delivery address does not exist or does not belong to your account.',
                ]);
            }

            // 3. Validate Cart
            $cart = Cart::where('user_id', $user->id)
                ->with(['items.product.primaryImage', 'items.variant'])
                ->first();

            if (! $cart || $cart->items->isEmpty()) {
                throw ValidationException::withMessages([
                    'cart' => 'Your shopping cart is empty.',
                ]);
            }

            // 4. Pessimistic Inventory Lock & Stock Availability Verification
            foreach ($cart->items as $item) {
                $inventory = Inventory::where('product_id', $item->product_id)
                    ->where('variant_id', $item->variant_id)
                    ->lockForUpdate()
                    ->first();

                if (! $inventory) {
                    throw ValidationException::withMessages([
                        'stock' => "Product '{$item->product->name_en}' is currently out of stock.",
                    ]);
                }

                $available = $inventory->quantity_on_hand - $inventory->quantity_reserved;
                if ($available < $item->quantity) {
                    throw ValidationException::withMessages([
                        'stock' => "Insufficient stock for '{$item->product->name_en}'. Only {$available} units available.",
                    ]);
                }

                // Pessimistically reserve stock for this order
                $inventory->increment('quantity_reserved', $item->quantity);
            }

            // 5. Server-side authoritative pricing computation
            $pricing = $this->pricingService->calculateCart($cart);

            // 6. Create Order record
            $order = Order::create([
                'user_id' => $user->id,
                'address_id' => $address->id,
                'status' => 'pending_payment',
                'payment_status' => 'unpaid',
                'delivery_method' => $deliveryMethod,
                'subtotal_piastres' => $pricing['subtotal_piastres'],
                'tax_piastres' => $pricing['tax_piastres'],
                'shipping_fee_piastres' => $pricing['shipping_fee_piastres'],
                'discount_piastres' => $pricing['discount_piastres'],
                'total_piastres' => $pricing['total_piastres'],
                'currency' => 'EGP',
                'idempotency_key' => $idempotencyKey,
                'notes' => $notes,
            ]);

            // 7. Snapshot Order Items
            foreach ($pricing['items'] as $itemData) {
                $order->items()->create([
                    'product_id' => $itemData['product_id'],
                    'variant_id' => $itemData['variant_id'],
                    'snapshot_product_name' => $itemData['name_en'],
                    'snapshot_sku' => $itemData['sku'],
                    'snapshot_image_url' => $itemData['primary_image_url'],
                    'unit_price_piastres' => $itemData['unit_price_piastres'],
                    'tax_rate_percent' => 14.00,
                    'quantity' => $itemData['quantity'],
                    'total_piastres' => $itemData['total_price_piastres'],
                ]);
            }

            // 8. Order Status History Initial Trace
            OrderStatusHistory::create([
                'order_id' => $order->id,
                'previous_status' => null,
                'new_status' => 'pending_payment',
                'changed_by_user_id' => $user->id,
                'note' => 'Order initiated at checkout.',
            ]);

            // 9. Process Payment (Card / COD)
            $this->paymentService->process($order, $paymentMethod, $paymentPayload);

            // 10. Clear Cart Items
            $cart->items()->delete();

            // 11. Dispatch Notification to User
            $user->notify(new OrderStatusUpdatedNotification(
                order: $order,
                title: "Order {$order->order_number} Confirmed",
                body: "Your order {$order->order_number} has been received and queued for dispatch. Total: EGP ".number_format($order->total_piastres / 100, 2),
                icon: 'verified',
            ));

            return $order->fresh(['items', 'address', 'latestPayment', 'statusHistory']);
        });
    }
}

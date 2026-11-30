<?php

namespace App\Services\Payment;

use App\Models\Inventory;
use App\Models\Order;
use App\Models\OrderStatusHistory;
use App\Models\Payment;
use Illuminate\Support\Facades\DB;

class PaymentService
{
    public function __construct(
        protected CashOnDeliveryGateway $codGateway,
        protected PaymobGateway $paymobGateway,
    ) {}

    protected function resolveGateway(string $paymentMethod): PaymentGatewayInterface
    {
        return match (strtolower($paymentMethod)) {
            'cod', 'cash_on_delivery' => $this->codGateway,
            default => $this->paymobGateway,
        };
    }

    /**
     * Process payment for an order and apply status transitions and inventory adjustments.
     */
    public function process(Order $order, string $paymentMethod, array $payload = []): Payment
    {
        $gatewayInstance = $this->resolveGateway($paymentMethod);
        $gatewayName = ($gatewayInstance instanceof CashOnDeliveryGateway) ? 'cod' : 'paymob';

        $result = $gatewayInstance->process($order, $paymentMethod, $payload);

        return DB::transaction(function () use ($order, $paymentMethod, $gatewayName, $result) {
            $payment = Payment::create([
                'order_id' => $order->id,
                'gateway' => $gatewayName,
                'transaction_id' => $result->transactionId,
                'payment_method' => $paymentMethod,
                'amount_piastres' => $order->total_piastres,
                'currency' => $order->currency,
                'status' => $result->status,
                'raw_payload' => $result->rawPayload,
                'error_message' => $result->errorMessage,
            ]);

            if ($result->status === 'successful') {
                $prevStatus = $order->status;
                $order->update([
                    'payment_status' => 'captured',
                    'status' => 'confirmed',
                    'paid_at' => now(),
                ]);

                // Deduct reserved stock and physical stock upon successful payment
                foreach ($order->items as $item) {
                    $inventory = Inventory::where('product_id', $item->product_id)
                        ->where('variant_id', $item->variant_id)
                        ->lockForUpdate()
                        ->first();

                    if ($inventory) {
                        $inventory->decrement('quantity_on_hand', $item->quantity);
                        $inventory->decrement('quantity_reserved', $item->quantity);
                    }
                }

                OrderStatusHistory::create([
                    'order_id' => $order->id,
                    'previous_status' => $prevStatus,
                    'new_status' => 'confirmed',
                    'changed_by_user_id' => $order->user_id,
                    'note' => "Payment captured via {$gatewayName} (Tx: {$result->transactionId})",
                ]);
            } elseif ($result->status === 'pending' && $gatewayName === 'cod') {
                $prevStatus = $order->status;
                $order->update([
                    'payment_status' => 'unpaid',
                    'status' => 'confirmed',
                ]);

                OrderStatusHistory::create([
                    'order_id' => $order->id,
                    'previous_status' => $prevStatus,
                    'new_status' => 'confirmed',
                    'changed_by_user_id' => $order->user_id,
                    'note' => 'Order confirmed with Cash on Delivery (COD). Stock reserved.',
                ]);
            } elseif ($result->status === 'failed') {
                $order->update([
                    'payment_status' => 'failed',
                ]);

                OrderStatusHistory::create([
                    'order_id' => $order->id,
                    'previous_status' => $order->status,
                    'new_status' => $order->status,
                    'changed_by_user_id' => $order->user_id,
                    'note' => "Payment failed: {$result->errorMessage}",
                ]);
            }

            return $payment;
        });
    }
}

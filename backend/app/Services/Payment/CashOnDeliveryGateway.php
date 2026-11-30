<?php

namespace App\Services\Payment;

use App\Models\Order;

class CashOnDeliveryGateway implements PaymentGatewayInterface
{
    public function process(Order $order, string $paymentMethod, array $payload = []): PaymentResult
    {
        $transactionId = 'COD-'.$order->order_number;

        return PaymentResult::pending(
            transactionId: $transactionId,
            rawPayload: [
                'type' => 'cash_on_delivery',
                'order_number' => $order->order_number,
                'amount_piastres' => $order->total_piastres,
            ]
        );
    }
}

<?php

namespace App\Services\Payment;

use App\Models\Order;
use Illuminate\Support\Str;

class PaymobGateway implements PaymentGatewayInterface
{
    public function process(Order $order, string $paymentMethod, array $payload = []): PaymentResult
    {
        // Check for simulated failure flag in testing or payload
        if (! empty($payload['simulate_failure'])) {
            return PaymentResult::failure('Simulated payment rejection: Insufficient card balance or 3DS authentication failure.');
        }

        $txId = 'PAYMOB-TX-'.time().'-'.strtoupper(Str::random(8));

        return PaymentResult::success(
            transactionId: $txId,
            rawPayload: [
                'gateway' => 'paymob',
                'payment_method' => $paymentMethod,
                'order_number' => $order->order_number,
                'amount_piastres' => $order->total_piastres,
                'currency' => $order->currency,
                'auth_code' => strtoupper(Str::random(6)),
            ]
        );
    }
}

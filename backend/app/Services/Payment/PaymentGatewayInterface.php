<?php

namespace App\Services\Payment;

use App\Models\Order;

interface PaymentGatewayInterface
{
    /**
     * Process a payment for the specified order.
     */
    public function process(Order $order, string $paymentMethod, array $payload = []): PaymentResult;
}

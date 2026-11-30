<?php

namespace App\Services\Payment;

class PaymentResult
{
    public function __construct(
        public bool $isSuccessful,
        public string $status, // 'successful', 'pending', 'failed'
        public ?string $transactionId = null,
        public ?string $redirectUrl = null,
        public ?string $errorMessage = null,
        public ?array $rawPayload = null,
    ) {}

    public static function success(string $transactionId, ?array $rawPayload = null): self
    {
        return new self(
            isSuccessful: true,
            status: 'successful',
            transactionId: $transactionId,
            rawPayload: $rawPayload,
        );
    }

    public static function pending(?string $transactionId = null, ?string $redirectUrl = null, ?array $rawPayload = null): self
    {
        return new self(
            isSuccessful: true,
            status: 'pending',
            transactionId: $transactionId,
            redirectUrl: $redirectUrl,
            rawPayload: $rawPayload,
        );
    }

    public static function failure(string $errorMessage, ?array $rawPayload = null): self
    {
        return new self(
            isSuccessful: false,
            status: 'failed',
            errorMessage: $errorMessage,
            rawPayload: $rawPayload,
        );
    }
}

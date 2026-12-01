<?php

namespace App\Services\Nexus;

use App\Enums\Nexus\MessageType;
use App\Models\NexusConversation;

class NexusScamGuardService
{
    /**
     * Inspect an incoming message for potential scam/off-platform indicators.
     *
     * @return array<int, array{code: string, severity: string, message: string}>
     */
    public function inspect(NexusConversation $conversation, ?string $body, MessageType $type): array
    {
        if ($type === MessageType::System || $body === null || trim($body) === '') {
            return [];
        }

        $flags = [];
        $normalizedBody = trim($body);

        $existingCount = $conversation->messages()
            ->where('type', '!=', MessageType::System->value)
            ->count();

        if ($existingCount < 3 && $this->containsEarlyContactInfo($normalizedBody)) {
            $flags[] = [
                'code' => 'early_contact_sharing',
                'severity' => 'warning',
                'message' => 'Phone number or WhatsApp contact detected in early messages. Keep negotiations on Nexus for your safety.',
            ];
        }

        if ($this->containsOffPlatformPayment($normalizedBody)) {
            $flags[] = [
                'code' => 'off_platform_payment',
                'severity' => 'high',
                'message' => 'Off-platform payment link or transfer keyword detected. Never pay before inspecting the item in person.',
            ];
        }

        return $flags;
    }

    private function containsEarlyContactInfo(string $body): bool
    {
        // Egyptian mobile numbers (010, 011, 012, 015) or international phone numbers with + / separators
        $phonePattern = '/(?:\+?20[\s\-]?1[0125]\d{8}|(?<!\d)01[0125]\d{8}(?!\d)|\+\d{1,3}[\s\-]?\d{2,4}[\s\-]?\d{3,4}[\s\-]?\d{3,4})/';
        if (preg_match($phonePattern, $body) === 1) {
            return true;
        }

        // WhatsApp keywords / links (English & Arabic)
        $whatsappPattern = '/(?:\b(?:whatsapp|whats\s*app|watsapp|wa\.me)\b|واتساب|واتس\s*اب|الواتس)/iu';

        return preg_match($whatsappPattern, $body) === 1;
    }

    private function containsOffPlatformPayment(string $body): bool
    {
        $paymentLinkPattern = '/(?:https?:\/\/)?(?:[\w.-]*\.)?(?:instapay\.eg|ipn\.eg|paypal\.me|paypal\.com|wise\.com|binance\.com|bit\.ly|tinyurl\.com|t\.me\/)/iu';
        if (preg_match($paymentLinkPattern, $body) === 1) {
            return true;
        }

        $paymentKeywordPattern = '/(?:\b(?:instapay|vodafone\s*cash|etisalat\s*cash|orange\s*cash|we\s*pay|fawry|western\s*union|moneygram|bank\s*transfer|wire\s*transfer|usdt|crypto)\b|انستاباي|فودافون\s*كاش|اتصالات\s*كاش|اورنج\s*كاش|تحويل\s*بنكي|فوري)/iu';

        return preg_match($paymentKeywordPattern, $body) === 1;
    }
}

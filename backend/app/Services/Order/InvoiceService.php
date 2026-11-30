<?php

namespace App\Services\Order;

use App\Models\Order;

class InvoiceService
{
    public const COMPANY_NAME = 'Cave X Hardware Labs S.A.E.';

    public const TAX_REGISTRATION_NUMBER = 'TRN-784-930-112';

    public const COMMERCIAL_REGISTRATION = 'CR-1049281';

    public const COMPANY_ADDRESS = 'Tech Park Building B4, Cairo Festival City, New Cairo, Egypt';

    public const COMPANY_PHONE = '+20 2 2849 0000';

    public const COMPANY_EMAIL = 'billing@cavex.tech';

    /**
     * Generate structured Egyptian VAT compliant invoice metadata.
     */
    public function generateInvoiceData(Order $order): array
    {
        $order->loadMissing(['items.product', 'address', 'latestPayment']);

        $invoiceNumber = 'INV-'.str_replace('CVX-', '', $order->order_number);

        $lineItems = $order->items->map(function ($item) {
            $unitPriceEgp = $item->unit_price_piastres / 100.0;
            $totalPriceEgp = $item->total_piastres / 100.0;
            $taxAmountEgp = round(($totalPriceEgp * (float) $item->tax_rate_percent) / 100.0, 2);

            return [
                'id' => $item->id,
                'sku' => $item->snapshot_sku,
                'name' => $item->snapshot_product_name,
                'image_url' => $item->snapshot_image_url,
                'quantity' => $item->quantity,
                'unit_price_piastres' => $item->unit_price_piastres,
                'unit_price_egp' => $unitPriceEgp,
                'tax_rate_percent' => (float) $item->tax_rate_percent,
                'tax_amount_egp' => $taxAmountEgp,
                'total_piastres' => $item->total_piastres,
                'total_egp' => $totalPriceEgp,
            ];
        });

        return [
            'invoice_number' => $invoiceNumber,
            'order_number' => $order->order_number,
            'order_uuid' => $order->uuid,
            'issue_date' => ($order->paid_at ?? $order->created_at)->toIso8601String(),
            'currency' => $order->currency,
            'seller' => [
                'company_name' => self::COMPANY_NAME,
                'tax_registration_number' => self::TAX_REGISTRATION_NUMBER,
                'commercial_registration' => self::COMMERCIAL_REGISTRATION,
                'address' => self::COMPANY_ADDRESS,
                'phone' => self::COMPANY_PHONE,
                'email' => self::COMPANY_EMAIL,
            ],
            'customer' => [
                'name' => $order->address?->recipient_name ?? $order->user->name,
                'phone' => $order->address?->phone ?? $order->user->phone,
                'address' => $order->address?->street_address,
                'city' => $order->address?->city,
                'state_governorate' => $order->address?->state_governorate,
            ],
            'financials' => [
                'subtotal_piastres' => $order->subtotal_piastres,
                'subtotal_egp' => $order->subtotal_piastres / 100.0,
                'discount_piastres' => $order->discount_piastres,
                'discount_egp' => $order->discount_piastres / 100.0,
                'shipping_fee_piastres' => $order->shipping_fee_piastres,
                'shipping_fee_egp' => $order->shipping_fee_piastres / 100.0,
                'tax_piastres' => $order->tax_piastres,
                'tax_egp' => $order->tax_piastres / 100.0,
                'total_piastres' => $order->total_piastres,
                'total_egp' => $order->total_piastres / 100.0,
            ],
            'payment' => [
                'status' => $order->payment_status,
                'method' => $order->latestPayment?->payment_method ?? ($order->delivery_method === 'cod' ? 'cod' : 'unknown'),
                'transaction_id' => $order->latestPayment?->transaction_id,
                'paid_at' => $order->paid_at?->toIso8601String(),
            ],
            'items' => $lineItems,
        ];
    }

    /**
     * Render a print-ready cyber-industrial HTML invoice.
     */
    public function renderHtmlInvoice(Order $order): string
    {
        $data = $this->generateInvoiceData($order);

        $itemsHtml = '';
        foreach ($data['items'] as $item) {
            $unitFmt = number_format($item['unit_price_egp'], 2);
            $totalFmt = number_format($item['total_egp'], 2);
            $itemsHtml .= "<tr>
                <td style='padding: 10px; border-bottom: 1px solid #2A303C;'>
                    <strong style='color: #00E5FF;'>{$item['sku']}</strong><br/>
                    <span style='color: #FFFFFF;'>{$item['name']}</span>
                </td>
                <td style='padding: 10px; text-align: center; border-bottom: 1px solid #2A303C; color: #FFFFFF;'>{$item['quantity']}</td>
                <td style='padding: 10px; text-align: right; border-bottom: 1px solid #2A303C; color: #FFFFFF;'>EGP {$unitFmt}</td>
                <td style='padding: 10px; text-align: right; border-bottom: 1px solid #2A303C; color: #00E5FF; font-weight: bold;'>EGP {$totalFmt}</td>
            </tr>";
        }

        $subtotalFmt = number_format($data['financials']['subtotal_egp'], 2);
        $taxFmt = number_format($data['financials']['tax_egp'], 2);
        $shippingFmt = number_format($data['financials']['shipping_fee_egp'], 2);
        $totalFmt = number_format($data['financials']['total_egp'], 2);

        return "<!DOCTYPE html>
<html>
<head>
    <meta charset='utf-8'>
    <title>Invoice {$data['invoice_number']}</title>
    <style>
        body { font-family: 'Inter', -apple-system, sans-serif; background: #0F1115; color: #E2E2E8; margin: 0; padding: 40px; }
        .invoice-box { max-width: 800px; margin: auto; background: #171A21; border: 1px solid #2A303C; border-radius: 12px; padding: 32px; box-shadow: 0 8px 32px rgba(0,0,0,0.5); }
        .header { display: flex; justify-content: space-between; border-bottom: 2px solid #00E5FF; padding-bottom: 20px; }
        .logo { font-size: 24px; font-weight: 900; color: #00E5FF; letter-spacing: 1px; }
        .meta { text-align: right; font-size: 13px; color: #9AA3B2; }
        .meta strong { color: #FFFFFF; }
        .parties { display: flex; justify-content: space-between; margin: 24px 0; font-size: 13px; line-height: 1.5; }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; font-size: 13px; }
        th { background: #1F2430; color: #9AA3B2; text-align: left; padding: 10px; font-weight: 700; border-bottom: 1px solid #2A303C; }
        .totals { margin-top: 24px; display: flex; justify-content: flex-end; }
        .totals-table { width: 300px; font-size: 13px; }
        .totals-table td { padding: 6px 0; }
        .grand-total { font-size: 18px; font-weight: 900; color: #00E5FF; border-top: 2px solid #2A303C; padding-top: 10px; }
        .footer { margin-top: 40px; font-size: 11px; color: #9AA3B2; text-align: center; border-top: 1px solid #2A303C; padding-top: 16px; }
    </style>
</head>
<body>
    <div class='invoice-box'>
        <div class='header'>
            <div>
                <div class='logo'>CAVE X // HARDWARE</div>
                <div style='color: #9AA3B2; font-size: 11px; margin-top: 4px;'>Official Egyptian Tax Invoice (ETA Compliant)</div>
            </div>
            <div class='meta'>
                <div>Invoice: <strong>{$data['invoice_number']}</strong></div>
                <div>Order: <strong>{$data['order_number']}</strong></div>
                <div>Date: <strong>".date('Y-m-d H:i')."</strong></div>
            </div>
        </div>

        <div class='parties'>
            <div>
                <strong style='color: #00E5FF;'>ISSUED BY:</strong><br/>
                ".self::COMPANY_NAME.'<br/>
                TRN: '.self::TAX_REGISTRATION_NUMBER.'<br/>
                CR: '.self::COMMERCIAL_REGISTRATION.'<br/>
                '.self::COMPANY_ADDRESS."
            </div>
            <div style='text-align: right;'>
                <strong style='color: #00E5FF;'>BILLED TO:</strong><br/>
                {$data['customer']['name']}<br/>
                {$data['customer']['phone']}<br/>
                {$data['customer']['address']}<br/>
                {$data['customer']['city']}, {$data['customer']['state_governorate']}
            </div>
        </div>

        <table>
            <thead>
                <tr>
                    <th>Item Description</th>
                    <th style='text-align: center;'>Qty</th>
                    <th style='text-align: right;'>Unit Price</th>
                    <th style='text-align: right;'>Total (EGP)</th>
                </tr>
            </thead>
            <tbody>
                {$itemsHtml}
            </tbody>
        </table>

        <div class='totals'>
            <table class='totals-table'>
                <tr>
                    <td>Items Subtotal:</td>
                    <td style='text-align: right;'>EGP {$subtotalFmt}</td>
                </tr>
                <tr>
                    <td>Estimated Shipping:</td>
                    <td style='text-align: right;'>EGP {$shippingFmt}</td>
                </tr>
                <tr>
                    <td>Egyptian VAT (14%):</td>
                    <td style='text-align: right;'>EGP {$taxFmt}</td>
                </tr>
                <tr class='grand-total'>
                    <td>Total Amount:</td>
                    <td style='text-align: right;'>EGP {$totalFmt}</td>
                </tr>
            </table>
        </div>

        <div class='footer'>
            This is an electronically generated and certified sales invoice from Cave X Hardware Labs.<br/>
            All components are covered by manufacturer warranty in Egypt. Inquiries: ".self::COMPANY_EMAIL.'
        </div>
    </div>
</body>
</html>';
    }
}

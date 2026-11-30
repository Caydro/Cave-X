<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Services\Order\InvoiceService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

class OrderController extends Controller
{
    public function __construct(
        protected InvoiceService $invoiceService,
    ) {}

    /**
     * List paginated orders for the authenticated user.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $perPage = min(50, max(1, (int) $request->input('per_page', 10)));

        $orders = Order::where('user_id', $user->id)
            ->with(['items', 'address', 'latestPayment'])
            ->latest()
            ->paginate($perPage);

        return ApiResponse::success(
            $orders->items(),
            'Orders retrieved successfully.',
            200,
            [
                'current_page' => $orders->currentPage(),
                'last_page' => $orders->lastPage(),
                'per_page' => $orders->perPage(),
                'total' => $orders->total(),
            ]
        );
    }

    /**
     * View detailed order by order_number or uuid.
     */
    public function show(Request $request, string $identifier): JsonResponse
    {
        $user = $request->user();

        $order = Order::where('user_id', $user->id)
            ->where(function ($q) use ($identifier) {
                $q->where('order_number', $identifier)
                    ->orWhere('uuid', $identifier);
            })
            ->with(['items.product', 'address', 'statusHistory', 'payments'])
            ->firstOrFail();

        return ApiResponse::success($order, 'Order details retrieved successfully.');
    }

    /**
     * Generate or download Egyptian VAT invoice for an order.
     */
    public function invoice(Request $request, string $identifier): JsonResponse|Response
    {
        $user = $request->user();

        $order = Order::where('user_id', $user->id)
            ->where(function ($q) use ($identifier) {
                $q->where('order_number', $identifier)
                    ->orWhere('uuid', $identifier);
            })
            ->with(['items.product', 'address', 'latestPayment'])
            ->firstOrFail();

        if ($request->query('format') === 'html') {
            return response($this->invoiceService->renderHtmlInvoice($order))
                ->header('Content-Type', 'text/html');
        }

        $invoiceData = $this->invoiceService->generateInvoiceData($order);

        return ApiResponse::success($invoiceData, 'Invoice generated successfully.');
    }
}

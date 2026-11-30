<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Cart;
use App\Models\CartItem;
use App\Models\Category;
use App\Models\Product;
use App\Models\SavedBuild;
use App\Models\SavedBuildItem;
use App\Services\Builder\CompatibilityEngine;
use App\Services\Order\PricingService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class PcBuilderController extends Controller
{
    /**
     * Map of standard slot keys to category slug aliases.
     */
    protected array $slotCategoryMap = [
        'cpu' => 'processors-cpu',
        'motherboard' => 'motherboards',
        'ram' => 'memory-ram',
        'gpu' => 'graphics-cards-gpu',
        'storage' => 'storage',
        'psu' => 'power-supply-units',
        'case' => 'cases',
        'cooler' => 'cpu-coolers',
    ];

    public function __construct(
        protected CompatibilityEngine $engine,
        protected PricingService $pricingService
    ) {}

    /**
     * Resolve cart helper matching CartController.
     */
    protected function resolveCart(Request $request): Cart
    {
        $user = $request->user('sanctum');
        if ($user) {
            return Cart::firstOrCreate(['user_id' => $user->id]);
        }

        $guestId = $request->header('X-Guest-Id') ?: $request->input('guest_id');
        if (empty($guestId)) {
            $guestId = 'guest_'.Str::random(32);
        }

        return Cart::firstOrCreate(['guest_id' => $guestId]);
    }

    /**
     * Fetch component products grouped or filtered by slot key.
     * GET /api/v1/builder/components?slot=cpu
     */
    public function components(Request $request): JsonResponse
    {
        $slot = $request->query('slot');
        $query = Product::active()->with(['category', 'brand', 'images', 'attributes', 'inventory']);

        if ($slot && isset($this->slotCategoryMap[$slot])) {
            $categorySlug = $this->slotCategoryMap[$slot];
            $query->whereHas('category', function ($q) use ($categorySlug) {
                $q->where('slug', $categorySlug);
            });
        }

        $products = $query->paginate(24);

        $items = $products->through(function (Product $product) {
            return [
                'id' => $product->id,
                'uuid' => $product->uuid,
                'slug' => $product->slug,
                'sku' => $product->sku,
                'name_en' => $product->name_en,
                'name_ar' => $product->name_ar,
                'base_price_piastres' => $product->base_price_piastres,
                'sale_price_piastres' => $product->sale_price_piastres,
                'is_in_stock' => $product->isInStock(),
                'primary_image' => $product->images->firstWhere('is_primary', true)?->image_url ?? $product->images->first()?->image_url,
                'brand' => $product->brand ? ['name' => $product->brand->name, 'slug' => $product->brand->slug] : null,
                'category' => ['name_en' => $product->category->name_en, 'slug' => $product->category->slug],
                'attributes' => $product->attributes->mapWithKeys(fn ($attr) => [
                    $attr->attribute_key => [
                        'value' => $attr->attribute_value,
                        'unit' => $attr->attribute_unit,
                    ],
                ]),
            ];
        });

        return ApiResponse::success([
            'slot' => $slot,
            'components' => $items->items(),
            'current_page' => $items->currentPage(),
            'last_page' => $items->lastPage(),
            'total' => $items->total(),
        ]);
    }

    /**
     * Real-time build validation and TDP headroom calculation.
     * POST /api/v1/builder/validate
     */
    public function validateBuild(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'components' => 'required|array',
            'components.cpu' => 'nullable|integer|exists:products,id',
            'components.motherboard' => 'nullable|integer|exists:products,id',
            'components.ram' => 'nullable|integer|exists:products,id',
            'components.gpu' => 'nullable|integer|exists:products,id',
            'components.storage' => 'nullable|integer|exists:products,id',
            'components.psu' => 'nullable|integer|exists:products,id',
            'components.case' => 'nullable|integer|exists:products,id',
            'components.cooler' => 'nullable|integer|exists:products,id',
        ]);

        $componentMap = [];
        foreach ($validated['components'] as $slot => $productId) {
            if ($productId) {
                $componentMap[$slot] = Product::with('attributes', 'brand', 'images')->find($productId);
            }
        }

        $result = $this->engine->evaluate($componentMap);

        return ApiResponse::success($result);
    }

    /**
     * Save rig configuration and obtain shareable code.
     * POST /api/v1/builder/save
     */
    public function saveBuild(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'title' => 'nullable|string|max:120',
            'description' => 'nullable|string|max:500',
            'components' => 'required|array',
        ]);

        $user = $request->user('sanctum');
        $componentMap = [];

        foreach ($validated['components'] as $slot => $productId) {
            if ($productId) {
                $componentMap[$slot] = Product::with('attributes', 'brand', 'images')->find($productId);
            }
        }

        $evaluation = $this->engine->evaluate($componentMap);

        $shareCode = 'CVX-RIG-'.strtoupper(Str::random(6));

        $build = DB::transaction(function () use ($user, $validated, $evaluation, $shareCode, $componentMap) {
            $savedBuild = SavedBuild::create([
                'uuid' => (string) Str::uuid(),
                'user_id' => $user?->id,
                'share_code' => $shareCode,
                'title' => $validated['title'] ?? 'Custom Gaming Rig',
                'description' => $validated['description'] ?? null,
                'total_price_piastres' => $evaluation['total_price_piastres'],
                'total_tdp_watts' => $evaluation['total_tdp_watts'],
                'recommended_psu_watts' => $evaluation['recommended_psu_watts'],
                'is_compatible' => $evaluation['is_compatible'],
                'compatibility_notes' => $evaluation['checks'],
            ]);

            foreach ($componentMap as $slot => $product) {
                if ($product instanceof Product) {
                    SavedBuildItem::create([
                        'saved_build_id' => $savedBuild->id,
                        'product_id' => $product->id,
                        'slot_key' => $slot,
                        'quantity' => 1,
                        'unit_price_piastres' => $product->sale_price_piastres ?? $product->base_price_piastres,
                    ]);
                }
            }

            return $savedBuild;
        });

        $build->load('items.product.images', 'items.product.brand');

        return ApiResponse::success([
            'build' => $build,
            'evaluation' => $evaluation,
            'share_code' => $shareCode,
            'share_url' => url('/api/v1/builder/rig/'.$shareCode),
        ], 'Rig configuration saved successfully.', 201);
    }

    /**
     * Get user's saved builds.
     * GET /api/v1/builder/saved
     */
    public function savedBuilds(Request $request): JsonResponse
    {
        $user = $request->user('sanctum');
        if (! $user) {
            return ApiResponse::unauthorized('Authentication required.');
        }

        $builds = SavedBuild::where('user_id', $user->id)
            ->with(['items.product.images', 'items.product.brand'])
            ->latest()
            ->paginate(15);

        return ApiResponse::success($builds);
    }

    /**
     * View shared rig by share code or UUID.
     * GET /api/v1/builder/rig/{code}
     */
    public function show(string $code): JsonResponse
    {
        $build = SavedBuild::where('share_code', $code)
            ->orWhere('uuid', $code)
            ->with(['items.product.images', 'items.product.brand', 'items.product.attributes'])
            ->firstOrFail();

        return ApiResponse::success($build);
    }

    /**
     * Add entire rig or selected components to cart in one atomic operation.
     * POST /api/v1/builder/add-to-cart
     */
    public function addToCart(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'build_id' => 'nullable|exists:saved_builds,id',
            'component_ids' => 'nullable|array',
            'component_ids.*' => 'integer|exists:products,id',
            'guest_id' => 'nullable|string',
        ]);

        $productIds = [];

        if (! empty($validated['build_id'])) {
            $build = SavedBuild::with('items')->findOrFail($validated['build_id']);
            $productIds = $build->items->pluck('product_id')->toArray();
        } elseif (! empty($validated['component_ids'])) {
            $productIds = $validated['component_ids'];
        }

        if (empty($productIds)) {
            return ApiResponse::error('No components provided to add to cart.', 422);
        }

        $cart = $this->resolveCart($request);

        DB::transaction(function () use ($cart, $productIds) {
            foreach ($productIds as $productId) {
                $product = Product::active()->findOrFail($productId);
                $cartItem = CartItem::where('cart_id', $cart->id)
                    ->where('product_id', $product->id)
                    ->first();

                if ($cartItem) {
                    $cartItem->increment('quantity', 1);
                } else {
                    CartItem::create([
                        'cart_id' => $cart->id,
                        'product_id' => $product->id,
                        'quantity' => 1,
                    ]);
                }
            }
        });

        $pricing = $this->pricingService->calculateCart($cart);

        return ApiResponse::success([
            'added_items_count' => count($productIds),
            'cart' => $pricing,
        ], count($productIds).' rig components synced to cart.');
    }
}

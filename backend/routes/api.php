<?php

use App\Http\Controllers\Api\V1\AddressController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\BrandController;
use App\Http\Controllers\Api\V1\CartController;
use App\Http\Controllers\Api\V1\CategoryController;
use App\Http\Controllers\Api\V1\CheckoutController;
use App\Http\Controllers\Api\V1\CompareController;
use App\Http\Controllers\Api\V1\HealthController;
use App\Http\Controllers\Api\V1\HomeController;
use App\Http\Controllers\Api\V1\NotificationController;
use App\Http\Controllers\Api\V1\OrderController;
use App\Http\Controllers\Api\V1\PcBuilderController;
use App\Http\Controllers\Api\V1\ProductController;
use App\Http\Controllers\Api\V1\SearchController;
use App\Http\Controllers\Api\V1\WishlistController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes - Cave X API v1
|--------------------------------------------------------------------------
*/

Route::prefix('v1')->group(function () {
    // Health and App Configuration
    Route::get('/health', [HealthController::class, 'health'])->name('api.v1.health');
    Route::get('/app-config', [HealthController::class, 'appConfig'])->name('api.v1.app-config');

    // Home Aggregated Feed
    Route::get('/home/sections', [HomeController::class, 'sections'])->name('api.v1.home.sections');

    // Catalog Routes
    Route::get('/categories', [CategoryController::class, 'index'])->name('api.v1.categories.index');
    Route::get('/brands', [BrandController::class, 'index'])->name('api.v1.brands.index');
    Route::get('/products', [ProductController::class, 'index'])->name('api.v1.products.index');
    Route::get('/products/by-barcode/{code}', [ProductController::class, 'byBarcode'])->name('api.v1.products.barcode');
    Route::get('/products/{id_or_slug}', [ProductController::class, 'show'])->name('api.v1.products.show');

    // Search & Suggestions
    Route::get('/search', [SearchController::class, 'search'])->name('api.v1.search');
    Route::get('/search/suggestions', [SearchController::class, 'suggestions'])->name('api.v1.search.suggestions');

    // Cart Routes (Public for guest / authenticated)
    Route::get('/cart', [CartController::class, 'index'])->name('api.v1.cart.index');
    Route::post('/cart/items', [CartController::class, 'addItem'])->name('api.v1.cart.items.add');
    Route::patch('/cart/items/{id}', [CartController::class, 'updateItem'])->name('api.v1.cart.items.update');
    Route::delete('/cart/items/{id}', [CartController::class, 'removeItem'])->name('api.v1.cart.items.remove');
    Route::delete('/cart', [CartController::class, 'clear'])->name('api.v1.cart.clear');

    // Compare Routes (Supports both guest with X-Guest-Id and user)
    Route::get('/compare', [CompareController::class, 'index'])->name('api.v1.compare.index');
    Route::post('/compare/toggle', [CompareController::class, 'toggle'])->name('api.v1.compare.toggle');
    Route::delete('/compare/{productId}', [CompareController::class, 'remove'])->name('api.v1.compare.remove');
    Route::delete('/compare', [CompareController::class, 'clear'])->name('api.v1.compare.clear');

    // PC Builder Configurator
    Route::prefix('builder')->group(function () {
        Route::get('/components', [PcBuilderController::class, 'components'])->name('api.v1.builder.components');
        Route::post('/validate', [PcBuilderController::class, 'validateBuild'])->name('api.v1.builder.validate');
        Route::post('/save', [PcBuilderController::class, 'saveBuild'])->name('api.v1.builder.save');
        Route::get('/rig/{code}', [PcBuilderController::class, 'show'])->name('api.v1.builder.show');
        Route::post('/add-to-cart', [PcBuilderController::class, 'addToCart'])->name('api.v1.builder.add-to-cart');
    });

    // Authentication Routes (Rate limited: 10 per minute)
    Route::prefix('auth')->middleware('throttle:10,1')->group(function () {
        Route::post('/register', [AuthController::class, 'register'])->name('api.v1.auth.register');
        Route::post('/login', [AuthController::class, 'login'])->name('api.v1.auth.login');
        Route::post('/otp/send', [AuthController::class, 'sendOtp'])->name('api.v1.auth.otp.send');
        Route::post('/otp/verify', [AuthController::class, 'verifyOtp'])->name('api.v1.auth.otp.verify');
        Route::post('/password/forgot', [AuthController::class, 'forgotPassword'])->name('api.v1.auth.password.forgot');
        Route::post('/password/reset', [AuthController::class, 'resetPassword'])->name('api.v1.auth.password.reset');
    });

    // Authenticated Routes (Sanctum)
    Route::middleware('auth:sanctum')->group(function () {
        Route::prefix('auth')->group(function () {
            Route::get('/me', [AuthController::class, 'me'])->name('api.v1.auth.me');
            Route::put('/profile', [AuthController::class, 'updateProfile'])->name('api.v1.auth.profile.update');
            Route::put('/password', [AuthController::class, 'updatePassword'])->name('api.v1.auth.password.update');
            Route::post('/logout', [AuthController::class, 'logout'])->name('api.v1.auth.logout');
            Route::post('/logout-all', [AuthController::class, 'logoutAll'])->name('api.v1.auth.logout-all');
            Route::delete('/account', [AuthController::class, 'deleteAccount'])->name('api.v1.auth.delete-account');
        });

        // Cart guest-to-user merge
        Route::post('/cart/merge', [CartController::class, 'merge'])->name('api.v1.cart.merge');

        // Wishlist
        Route::get('/wishlist', [WishlistController::class, 'index'])->name('api.v1.wishlist.index');
        Route::post('/wishlist/toggle', [WishlistController::class, 'toggle'])->name('api.v1.wishlist.toggle');

        // Shipping Addresses
        Route::get('/addresses', [AddressController::class, 'index'])->name('api.v1.addresses.index');
        Route::post('/addresses', [AddressController::class, 'store'])->name('api.v1.addresses.store');
        Route::put('/addresses/{id}', [AddressController::class, 'update'])->name('api.v1.addresses.update');
        Route::patch('/addresses/{id}/default', [AddressController::class, 'setDefault'])->name('api.v1.addresses.default');
        Route::delete('/addresses/{id}', [AddressController::class, 'destroy'])->name('api.v1.addresses.destroy');

        // Checkout
        Route::get('/checkout/summary', [CheckoutController::class, 'summary'])->name('api.v1.checkout.summary');
        Route::post('/checkout/process', [CheckoutController::class, 'process'])->name('api.v1.checkout.process');

        // Orders & Invoices
        Route::get('/orders', [OrderController::class, 'index'])->name('api.v1.orders.index');
        Route::get('/orders/{identifier}', [OrderController::class, 'show'])->name('api.v1.orders.show');
        Route::get('/orders/{identifier}/invoice', [OrderController::class, 'invoice'])->name('api.v1.orders.invoice');

        // Notifications
        Route::get('/notifications', [NotificationController::class, 'index'])->name('api.v1.notifications.index');
        Route::patch('/notifications/{id}/read', [NotificationController::class, 'markAsRead'])->name('api.v1.notifications.read');
        Route::patch('/notifications/read-all', [NotificationController::class, 'markAllAsRead'])->name('api.v1.notifications.read-all');

        // Saved PC Builds
        Route::get('/builder/saved', [PcBuilderController::class, 'savedBuilds'])->name('api.v1.builder.saved');
    });
});

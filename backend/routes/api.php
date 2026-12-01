<?php

use App\Http\Controllers\Api\V1\AddressController;
use App\Http\Controllers\Api\V1\AdminDatabaseController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\BrandController;
use App\Http\Controllers\Api\V1\CartController;
use App\Http\Controllers\Api\V1\CategoryController;
use App\Http\Controllers\Api\V1\CheckoutController;
use App\Http\Controllers\Api\V1\CompareController;
use App\Http\Controllers\Api\V1\DeviceTokenController;
use App\Http\Controllers\Api\V1\Hardware\BuilderCompatibilityController;
use App\Http\Controllers\Api\V1\Hardware\BuilderReportController;
use App\Http\Controllers\Api\V1\Hardware\HardwareExplorerController;
use App\Http\Controllers\Api\V1\Hardware\LaptopCatalogController;
use App\Http\Controllers\Api\V1\Hardware\SoftwareController;
use App\Http\Controllers\Api\V1\Hardware\UserBuildController;
use App\Http\Controllers\Api\V1\HealthController;
use App\Http\Controllers\Api\V1\HomeController;
use App\Http\Controllers\Api\V1\Nexus\NexusConversationController;
use App\Http\Controllers\Api\V1\Nexus\NexusDealController;
use App\Http\Controllers\Api\V1\Nexus\NexusListingController;
use App\Http\Controllers\Api\V1\Nexus\NexusMeetupController;
use App\Http\Controllers\Api\V1\Nexus\NexusMessageController;
use App\Http\Controllers\Api\V1\Nexus\NexusOfferController;
use App\Http\Controllers\Api\V1\Nexus\NexusTrustController;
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
    Route::get('/search/hardware', [HardwareExplorerController::class, 'search'])->name('api.v1.search.hardware');

    // Hardware Knowledge Base Explorer
    Route::prefix('hardware')->group(function () {
        Route::get('/types', [HardwareExplorerController::class, 'types'])->name('api.v1.hardware.types');
        Route::get('/facets/{type}', [HardwareExplorerController::class, 'facets'])->name('api.v1.hardware.facets');
        Route::get('/{id}/similar', [HardwareExplorerController::class, 'similar'])->whereNumber('id')->name('api.v1.hardware.similar');
        Route::get('/{type}', [HardwareExplorerController::class, 'index'])->name('api.v1.hardware.index');
        Route::get('/{type}/{slug}', [HardwareExplorerController::class, 'show'])->name('api.v1.hardware.show');
    });

    // Laptops & Mobile Catalog
    Route::prefix('laptops')->group(function () {
        Route::get('/', [LaptopCatalogController::class, 'index'])->name('api.v1.laptops.index');
        Route::get('/{slug}', [LaptopCatalogController::class, 'show'])->name('api.v1.laptops.show');
    });

    // Software Catalog ('Can I Run It?')
    Route::get('/software', [SoftwareController::class, 'index'])->name('api.v1.software.index');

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
        Route::get('/components/{type}', [BuilderCompatibilityController::class, 'components'])->name('api.v1.builder.components.by-type');
        Route::post('/check', [BuilderCompatibilityController::class, 'check'])->name('api.v1.builder.check');
        Route::post('/report', [BuilderReportController::class, 'report'])
            ->middleware('throttle:builder-report')
            ->name('api.v1.builder.report');
        Route::get('/reports/{share_token}', [BuilderReportController::class, 'showByShareToken'])->name('api.v1.builder.reports.share');
        Route::get('/reports/{share_token}/export', [BuilderReportController::class, 'export'])->name('api.v1.builder.reports.export');
        Route::post('/compare', [BuilderReportController::class, 'compare'])->name('api.v1.builder.compare');
        Route::post('/upgrades', [BuilderReportController::class, 'upgrades'])->name('api.v1.builder.upgrades');
        Route::post('/can-i-run', [SoftwareController::class, 'canIRun'])->name('api.v1.builder.can-i-run');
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

        // User Builds (HKB v2)
        Route::get('/builds', [UserBuildController::class, 'index'])->name('api.v1.builds.index');
        Route::post('/builds', [UserBuildController::class, 'store'])->name('api.v1.builds.store');
        Route::get('/builds/{build}', [UserBuildController::class, 'show'])->name('api.v1.builds.show');
        Route::put('/builds/{build}', [UserBuildController::class, 'update'])->name('api.v1.builds.update');
        Route::delete('/builds/{build}', [UserBuildController::class, 'destroy'])->name('api.v1.builds.destroy');

        // Nexus P2P Marketplace (Authenticated)
        Route::prefix('nexus')->group(function () {
            Route::get('/my-listings', [NexusListingController::class, 'myListings'])->name('api.v1.nexus.my-listings');
            Route::get('/bookmarks', [NexusListingController::class, 'bookmarks'])->name('api.v1.nexus.bookmarks');
            Route::post('/listings', [NexusListingController::class, 'store'])->name('api.v1.nexus.listings.store');
            Route::put('/listings/{listing}', [NexusListingController::class, 'update'])->name('api.v1.nexus.listings.update');
            Route::delete('/listings/{listing}', [NexusListingController::class, 'destroy'])->name('api.v1.nexus.listings.destroy');
            Route::patch('/listings/{listing}/sold', [NexusListingController::class, 'markAsSold'])->name('api.v1.nexus.listings.sold');
            Route::post('/listings/{listing}/bookmark', [NexusListingController::class, 'toggleBookmark'])->name('api.v1.nexus.listings.bookmark');

            Route::get('/listings/{listing}/offers', [NexusOfferController::class, 'indexForListing'])->name('api.v1.nexus.listings.offers.index');
            Route::post('/listings/{listing}/offers', [NexusOfferController::class, 'store'])->name('api.v1.nexus.listings.offers.store');
            Route::get('/my-offers', [NexusOfferController::class, 'myOffers'])->name('api.v1.nexus.my-offers');
            Route::patch('/offers/{offer}/accept', [NexusOfferController::class, 'accept'])->name('api.v1.nexus.offers.accept');
            Route::post('/offers/{offer}/accept', [NexusOfferController::class, 'accept'])->name('api.v1.nexus.offers.accept.post');
            Route::patch('/offers/{offer}/reject', [NexusOfferController::class, 'reject'])->name('api.v1.nexus.offers.reject');
            Route::post('/offers/{offer}/decline', [NexusOfferController::class, 'decline'])->name('api.v1.nexus.offers.decline');
            Route::post('/offers/{offer}/counter', [NexusOfferController::class, 'counter'])->name('api.v1.nexus.offers.counter');
            Route::patch('/offers/{offer}/withdraw', [NexusOfferController::class, 'withdraw'])->name('api.v1.nexus.offers.withdraw');

            // Nexus Chat & Conversations
            Route::get('/conversations', [NexusConversationController::class, 'index'])->name('api.v1.nexus.conversations.index');
            Route::post('/conversations', [NexusConversationController::class, 'store'])->name('api.v1.nexus.conversations.store');
            Route::get('/conversations/unread-count', [NexusConversationController::class, 'unreadCount'])->name('api.v1.nexus.conversations.unread-count');
            Route::get('/conversations/{conversation}', [NexusConversationController::class, 'show'])->name('api.v1.nexus.conversations.show');
            Route::patch('/conversations/{conversation}/read', [NexusConversationController::class, 'markRead'])->name('api.v1.nexus.conversations.read');
            Route::post('/conversations/{conversation}/typing', [NexusConversationController::class, 'typing'])->name('api.v1.nexus.conversations.typing');
            Route::post('/conversations/{conversation}/offers', [NexusOfferController::class, 'storeInConversation'])->name('api.v1.nexus.conversations.offers.store');

            // Nexus Deals
            Route::get('/deals/{deal}', [NexusDealController::class, 'show'])->name('api.v1.nexus.deals.show');
            Route::post('/deals/{deal}/cancel', [NexusDealController::class, 'cancel'])->name('api.v1.nexus.deals.cancel');
            Route::post('/deals/{deal}/arrived', [NexusDealController::class, 'arrived'])->name('api.v1.nexus.deals.arrived');
            Route::post('/deals/{deal}/handshake', [NexusDealController::class, 'handshake'])->name('api.v1.nexus.deals.handshake');
            Route::post('/deals/{deal}/complete', [NexusDealController::class, 'complete'])->name('api.v1.nexus.deals.complete');

            // Nexus Meetups
            Route::post('/deals/{deal}/meetups', [NexusMeetupController::class, 'store'])->name('api.v1.nexus.deals.meetups.store');
            Route::post('/meetups/{meetup}/accept', [NexusMeetupController::class, 'accept'])->name('api.v1.nexus.meetups.accept');
            Route::post('/meetups/{meetup}/decline', [NexusMeetupController::class, 'decline'])->name('api.v1.nexus.meetups.decline');

            // Nexus Trust, Reviews, Block & Reports
            Route::post('/deals/{deal}/reviews', [NexusTrustController::class, 'storeReview'])->name('api.v1.nexus.deals.reviews.store');
            Route::post('/users/{user}/block', [NexusTrustController::class, 'block'])->name('api.v1.nexus.users.block');
            Route::delete('/users/{user}/block', [NexusTrustController::class, 'unblock'])->name('api.v1.nexus.users.unblock');
            Route::post('/reports', [NexusTrustController::class, 'storeReport'])->name('api.v1.nexus.reports.store');

            Route::get('/conversations/{conversation}/messages', [NexusMessageController::class, 'index'])->name('api.v1.nexus.messages.index');
            Route::post('/conversations/{conversation}/messages', [NexusMessageController::class, 'store'])
                ->middleware('throttle:nexus-messages')
                ->name('api.v1.nexus.messages.store');

            Route::post('/upload-image', [NexusListingController::class, 'uploadImage'])->name('api.v1.nexus.upload-image');
        });

        // Device Push Tokens
        Route::post('/devices', [DeviceTokenController::class, 'store'])->name('api.v1.devices.store');
        Route::delete('/devices', [DeviceTokenController::class, 'destroy'])->name('api.v1.devices.destroy');

        // Admin Database Maintenance
        Route::post('/admin/database/reset', [AdminDatabaseController::class, 'reset'])->name('api.v1.admin.database.reset');
    });

    // Nexus P2P Marketplace (Public)
    Route::prefix('nexus')->group(function () {
        Route::get('/listings', [NexusListingController::class, 'index'])->name('api.v1.nexus.listings.index');
        Route::get('/listings/{id_or_slug}', [NexusListingController::class, 'show'])->name('api.v1.nexus.listings.show');
        Route::get('/safe-spots', [NexusMeetupController::class, 'safeSpots'])->name('api.v1.nexus.safe-spots.index');
        Route::get('/users/{user}/reviews', [NexusTrustController::class, 'userReviews'])->name('api.v1.nexus.users.reviews');
        Route::get('/users/{user}', [NexusTrustController::class, 'showProfile'])->name('api.v1.nexus.users.show');
    });
});

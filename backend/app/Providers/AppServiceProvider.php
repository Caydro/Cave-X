<?php

namespace App\Providers;

use App\Models\NexusConversation;
use App\Models\NexusDeal;
use App\Models\NexusMeetup;
use App\Modules\HardwareCatalog\Contracts\HardwareSearchInterface;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Observers\HardwareComponentObserver;
use App\Modules\HardwareCatalog\Search\MeilisearchDriver;
use App\Modules\HardwareCatalog\Search\MysqlFullTextSearchDriver;
use App\Modules\Reports\Models\UserBuild;
use App\Policies\NexusConversationPolicy;
use App\Policies\NexusDealPolicy;
use App\Policies\NexusMeetupPolicy;
use App\Policies\UserBuildPolicy;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        $this->app->bind(HardwareSearchInterface::class, function ($app) {
            $driver = config('hkb.search_driver', 'mysql');

            return $driver === 'meilisearch'
                ? $app->make(MeilisearchDriver::class)
                : $app->make(MysqlFullTextSearchDriver::class);
        });
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        Gate::policy(NexusConversation::class, NexusConversationPolicy::class);
        Gate::policy(NexusDeal::class, NexusDealPolicy::class);
        Gate::policy(NexusMeetup::class, NexusMeetupPolicy::class);
        Gate::policy(UserBuild::class, UserBuildPolicy::class);

        RateLimiter::for('nexus-messages', function (Request $request) {
            return Limit::perMinute(30)->by($request->user()?->id ?: $request->ip());
        });

        RateLimiter::for('builder-report', function (Request $request) {
            return Limit::perMinute(30)->by($request->user()?->id ?: $request->ip());
        });

        HardwareComponent::observe(HardwareComponentObserver::class);
    }
}

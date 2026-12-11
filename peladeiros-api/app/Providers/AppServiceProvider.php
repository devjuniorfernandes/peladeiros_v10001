<?php

namespace App\Providers;

use App\Contracts\FirebaseTokenVerifierInterface;
use App\Contracts\PushNotificationDispatcherInterface;
use App\Models\GameMatch;
use App\Models\Team;
use App\Models\TeamMembershipRequest;
use App\Policies\MatchPolicy;
use App\Policies\MembershipRequestPolicy;
use App\Policies\TeamPolicy;
use App\Services\Firebase\KreaitFirebaseTokenVerifier;
use App\Services\Firebase\KreaitPushNotificationDispatcher;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(FirebaseTokenVerifierInterface::class, KreaitFirebaseTokenVerifier::class);
        $this->app->bind(PushNotificationDispatcherInterface::class, KreaitPushNotificationDispatcher::class);
    }

    public function boot(): void
    {
        Gate::policy(Team::class, TeamPolicy::class);
        Gate::policy(GameMatch::class, MatchPolicy::class);
        Gate::policy(TeamMembershipRequest::class, MembershipRequestPolicy::class);

        RateLimiter::for('api', function (Request $request) {
            return Limit::perMinute(120)->by($request->user()?->id ?: $request->ip());
        });

        RateLimiter::for('auth-firebase', function (Request $request) {
            return Limit::perMinute(10)->by($request->ip());
        });
    }
}

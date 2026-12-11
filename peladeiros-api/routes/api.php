<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\DeletionRequestController;
use App\Http\Controllers\Api\V1\DiscoveryController;
use App\Http\Controllers\Api\V1\HomeController;
use App\Http\Controllers\Api\V1\LocationController;
use App\Http\Controllers\Api\V1\MatchController;
use App\Http\Controllers\Api\V1\MembershipRequestController;
use App\Http\Controllers\Api\V1\NotificationController;
use App\Http\Controllers\Api\V1\PlayerController;
use App\Http\Controllers\Api\V1\TeamController;
use App\Http\Controllers\LandingController;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    // Public System & Locations
    Route::get('/health', function () {
        DB::select('SELECT 1');

        return response()->json([
            'data' => [
                'status' => 'ok',
                'service' => 'peladeiros-api',
                'timestamp' => now()->toIso8601String(),
            ],
            'message' => 'API Peladeiros operacional.',
        ]);
    });

    Route::get('/locations/provinces', [LocationController::class, 'provinces']);
    Route::get('/locations/municipalities', [LocationController::class, 'allMunicipalities']);
    Route::get('/locations/provinces/{province}/municipalities', [LocationController::class, 'municipalities']);
    Route::get('/public/stats', [LandingController::class, 'publicStats']);
    Route::get('/public/matches', [LandingController::class, 'publicMatches']);
    Route::get('/public/app-config', [LandingController::class, 'publicAppConfig']);

    // Email & Password Auth (Primary) + Firebase Phone Auth (Inactive by default via AUTH_PHONE_ENABLED)
    Route::post('/auth/register', [AuthController::class, 'register'])
        ->middleware('throttle:auth-firebase');
    Route::post('/auth/login', [AuthController::class, 'login'])
        ->middleware('throttle:auth-firebase');
    Route::post('/auth/forgot-password', [AuthController::class, 'forgotPassword'])
        ->middleware('throttle:auth-firebase');
    Route::post('/auth/firebase', [AuthController::class, 'firebase'])
        ->middleware('throttle:auth-firebase');

    // Authenticated Endpoints (Sanctum)
    Route::middleware('auth:sanctum')->group(function () {
        // Auth & Session
        Route::get('/auth/me', [AuthController::class, 'me']);
        Route::patch('/auth/password', [AuthController::class, 'updatePassword']);
        Route::post('/auth/logout', [AuthController::class, 'logout']);
        Route::delete('/auth/account', [AuthController::class, 'destroyAccount']);
        Route::get('/deletion-requests/mine', [DeletionRequestController::class, 'mine']);
        Route::post('/deletion-requests', [DeletionRequestController::class, 'store']);

        // Fields
        Route::get('/fields', [LocationController::class, 'fields']);
        Route::post('/fields', [LocationController::class, 'storeField']);

        // Home & Discovery
        Route::get('/home', [HomeController::class, 'index']);
        Route::get('/discovery/teams', [DiscoveryController::class, 'teams']);
        Route::get('/discovery/players', [DiscoveryController::class, 'players']);
        Route::get('/discovery/opportunities', [DiscoveryController::class, 'opportunities']);

        // Player Profiles
        Route::post('/profile/player', [PlayerController::class, 'store']);
        Route::get('/profile/player', [PlayerController::class, 'me']);
        Route::patch('/profile/player', [PlayerController::class, 'update']);
        Route::post('/profile/player/photo', [PlayerController::class, 'uploadPhoto']);
        Route::get('/players/{userId}', [PlayerController::class, 'show']);
        Route::get('/players/{userId}/teams', [PlayerController::class, 'teams']);
        Route::get('/players/{userId}/matches', [PlayerController::class, 'matches']);

        // Teams & Roster
        Route::get('/my-teams', [TeamController::class, 'myTeams']);
        Route::post('/teams', [TeamController::class, 'store']);
        Route::get('/teams/{team}', [TeamController::class, 'show']);
        Route::patch('/teams/{team}', [TeamController::class, 'update']);
        Route::delete('/teams/{team}', [TeamController::class, 'destroy']);
        Route::post('/teams/{team}/emblem', [TeamController::class, 'uploadEmblem']);
        Route::post('/teams/{team}/cover', [TeamController::class, 'uploadCover']);
        Route::get('/teams/{team}/players', [TeamController::class, 'players']);
        Route::patch('/teams/{team}/players/{user}', [TeamController::class, 'updatePlayer']);
        Route::delete('/teams/{team}/players/{user}', [TeamController::class, 'removePlayer']);
        Route::post('/teams/{team}/leave', [TeamController::class, 'leave']);
        Route::get('/teams/{team}/matches', [TeamController::class, 'matches']);
        Route::post('/teams/{team}/report', [TeamController::class, 'report']);

        // Team Membership Requests & Invitations
        Route::post('/teams/{team}/join-requests', [MembershipRequestController::class, 'requestToJoin']);
        Route::post('/teams/{team}/invitations', [MembershipRequestController::class, 'invitePlayer']);
        Route::get('/me/membership-requests', [MembershipRequestController::class, 'myRequests']);
        Route::get('/teams/{team}/membership-requests', [MembershipRequestController::class, 'teamRequests']);
        Route::post('/membership-requests/{membershipRequest}/accept', [MembershipRequestController::class, 'accept']);
        Route::post('/membership-requests/{membershipRequest}/reject', [MembershipRequestController::class, 'reject']);
        Route::post('/membership-requests/{membershipRequest}/cancel', [MembershipRequestController::class, 'cancel']);

        // Matches & Results
        Route::get('/matches', [MatchController::class, 'index']);
        Route::post('/matches', [MatchController::class, 'store']);
        Route::get('/matches/{match}', [MatchController::class, 'show']);
        Route::post('/matches/{match}/accept', [MatchController::class, 'accept']);
        Route::post('/matches/{match}/reject', [MatchController::class, 'reject']);
        Route::post('/matches/{match}/cancel', [MatchController::class, 'cancel']);
        Route::post('/matches/{match}/join', [MatchController::class, 'joinOpen']);
        Route::delete('/matches/{match}/join', [MatchController::class, 'leaveOpen']);
        Route::post('/matches/{match}/attendance', [MatchController::class, 'respondAttendance']);
        Route::patch('/matches/{match}/open-slots', [MatchController::class, 'updateOpenSlots']);
        Route::post('/matches/{match}/rate-team', [MatchController::class, 'rateTeam']);
        Route::post('/matches/{match}/result', [MatchController::class, 'submitResult']);
        Route::post('/matches/{match}/result/confirm', [MatchController::class, 'confirmResult']);
        Route::post('/matches/{match}/result/contest', [MatchController::class, 'contestResult']);

        // FCM Device Tokens & Notifications
        Route::post('/devices/fcm-token', [NotificationController::class, 'registerDeviceToken']);
        Route::delete('/devices/fcm-token', [NotificationController::class, 'removeDeviceToken']);
        Route::get('/notifications', [NotificationController::class, 'index']);
        Route::patch('/notifications/{notification}/read', [NotificationController::class, 'markAsRead']);
        Route::post('/notifications/read-all', [NotificationController::class, 'markAllAsRead']);
    });
});

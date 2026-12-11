<?php

use App\Http\Controllers\Admin\AdminAuthController;
use App\Http\Controllers\Admin\AdminDashboardController;
use App\Http\Controllers\Admin\AdminManagementController;
use App\Http\Controllers\LandingController;
use Illuminate\Support\Facades\Route;

Route::get('/', [LandingController::class, 'index'])->name('landing');

Route::prefix('admin')->name('admin.')->group(function () {
    Route::get('/login', [AdminAuthController::class, 'showLogin'])->name('login');
    Route::post('/login', [AdminAuthController::class, 'login'])->name('login.submit');

    Route::middleware(['auth', 'admin'])->group(function () {
        Route::post('/logout', [AdminAuthController::class, 'logout'])->name('logout');
        Route::get('/', [AdminDashboardController::class, 'index'])->name('dashboard');

        // Equipas
        Route::get('/teams', [AdminManagementController::class, 'teams'])->name('teams.index');
        Route::post('/teams', [AdminManagementController::class, 'storeTeam'])->name('teams.store');
        Route::get('/teams/{teamId}', [AdminManagementController::class, 'showTeam'])->name('teams.show');
        Route::put('/teams/{teamId}', [AdminManagementController::class, 'updateTeam'])->name('teams.update');
        Route::post('/teams/{teamId}/toggle-official', [AdminManagementController::class, 'toggleTeamOfficial'])->name('teams.toggle-official');
        Route::post('/teams/{teamId}/toggle-active', [AdminManagementController::class, 'toggleTeamActive'])->name('teams.toggle-active');
        Route::post('/teams/{teamId}/assign-admin', [AdminManagementController::class, 'assignTeamAdmin'])->name('teams.assign-admin');
        Route::delete('/teams/{teamId}/force', [AdminManagementController::class, 'forceDeleteTeam'])->name('teams.force-delete');

        // Pedidos de Eliminação (48h)
        Route::get('/deletion-requests', [AdminManagementController::class, 'deletionRequests'])->name('deletion-requests.index');
        Route::post('/deletion-requests/{deletionRequest}', [AdminManagementController::class, 'handleDeletionRequest'])->name('deletion-requests.handle');

        // Campos
        Route::get('/fields', [AdminManagementController::class, 'fields'])->name('fields.index');
        Route::post('/fields', [AdminManagementController::class, 'storeField'])->name('fields.store');
        Route::put('/fields/{field}', [AdminManagementController::class, 'updateField'])->name('fields.update');
        Route::post('/fields/{field}/toggle-official', [AdminManagementController::class, 'toggleFieldOfficial'])->name('fields.toggle-official');
        Route::delete('/fields/{field}', [AdminManagementController::class, 'destroyField'])->name('fields.destroy');

        // Confrontos & Resultados
        Route::get('/matches', [AdminManagementController::class, 'matches'])->name('matches.index');
        Route::get('/matches/{match}', [AdminManagementController::class, 'showMatch'])->name('matches.show');
        Route::post('/matches/{match}/resolve-result', [AdminManagementController::class, 'resolveMatchResult'])->name('matches.resolve-result');
        Route::post('/matches/{match}/cancel', [AdminManagementController::class, 'cancelMatch'])->name('matches.cancel');

        // Denúncias de Equipas
        Route::get('/reports', [AdminManagementController::class, 'reports'])->name('reports.index');
        Route::post('/reports/{report}', [AdminManagementController::class, 'updateReport'])->name('reports.update');

        // Utilizadores & Jogadores
        Route::get('/users', [AdminManagementController::class, 'users'])->name('users.index');
        Route::post('/users/{userId}/toggle-status', [AdminManagementController::class, 'toggleUserStatus'])->name('users.toggle-status');
        Route::post('/users/{userId}/toggle-admin', [AdminManagementController::class, 'toggleUserAdmin'])->name('users.toggle-admin');

        // Províncias & Localidades
        Route::get('/locations', [AdminManagementController::class, 'locations'])->name('locations.index');
        Route::post('/locations/municipalities', [AdminManagementController::class, 'storeMunicipality'])->name('locations.municipalities.store');
        Route::post('/locations/municipalities/{municipality}/toggle', [AdminManagementController::class, 'toggleMunicipality'])->name('locations.municipalities.toggle');

        // Notificações Globais
        Route::get('/notifications', [AdminManagementController::class, 'notifications'])->name('notifications.index');
        Route::post('/notifications/broadcast', [AdminManagementController::class, 'broadcastNotification'])->name('notifications.broadcast');

        // App & Atualizações (Links das Lojas + Aviso na App)
        Route::get('/app-settings', [AdminManagementController::class, 'appSettings'])->name('app-settings.index');
        Route::post('/app-settings', [AdminManagementController::class, 'updateAppSettings'])->name('app-settings.update');
    });
});

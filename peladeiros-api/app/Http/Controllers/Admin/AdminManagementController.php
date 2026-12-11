<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AppSetting;
use App\Models\DeletionRequest;
use App\Models\Field;
use App\Models\GameMatch;
use App\Models\MatchResult;
use App\Models\Municipality;
use App\Models\Province;
use App\Models\Team;
use App\Models\TeamMembership;
use App\Models\TeamReport;
use App\Models\User;
use App\Services\AuthService;
use App\Services\NotificationService;
use App\Services\StatisticsService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\View\View;

class AdminManagementController extends Controller
{
    public function __construct(
        private readonly StatisticsService $statisticsService,
        private readonly NotificationService $notificationService,
        private readonly AuthService $authService,
    ) {}

    // ─── TEAMS ───────────────────────────────────────────────────────────────

    public function teams(Request $request): View
    {
        $query = Team::withTrashed()
            ->with(['province', 'municipality'])
            ->withCount('receivedRatings')
            ->withAvg('receivedRatings', 'rating');

        if ($request->filled('q')) {
            $q = trim((string) $request->string('q'));
            $query->where('name', 'like', "%{$q}%");
        }
        if ($request->filled('province_id')) {
            $query->where('province_id', $request->integer('province_id'));
        }
        if ($request->filled('official')) {
            $query->where('is_official', $request->boolean('official'));
        }

        $teams = $query->orderByDesc('is_official')->orderByDesc('created_at')->paginate(20)->withQueryString();
        $provinces = Province::query()->with(['municipalities' => fn ($q) => $q->where('is_active', true)->orderBy('name')])->orderBy('name')->get();

        return view('admin.teams.index', compact('teams', 'provinces'));
    }

    public function storeTeam(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'min:2', 'max:120'],
            'province_id' => ['required', 'integer', 'exists:provinces,id'],
            'municipality_id' => ['required', 'integer', 'exists:municipalities,id'],
            'description' => ['required', 'string', 'min:5', 'max:500'],
            'favorite_field_custom' => ['nullable', 'string', 'max:150'],
            'is_official' => ['sometimes', 'boolean'],
        ]);

        DB::transaction(function () use ($request, $validated): void {
            $slug = (Str::slug($validated['name']) ?: 'equipa').'-'.Str::lower(Str::random(5));

            $team = Team::query()->create([
                'created_by_user_id' => $request->user()->id,
                'name' => $validated['name'],
                'slug' => $slug,
                'province_id' => $validated['province_id'],
                'municipality_id' => $validated['municipality_id'],
                'description' => $validated['description'],
                'favorite_field_custom' => $validated['favorite_field_custom'] ?? null,
                'is_official' => $request->boolean('is_official', true),
                'active_players_count' => 1,
            ]);

            TeamMembership::query()->create([
                'team_id' => $team->id,
                'user_id' => $request->user()->id,
                'role' => 'manager',
                'status' => 'active',
                'joined_at' => now(),
            ]);
        });

        return back()->with('success', 'Equipa criada com sucesso pelo Backoffice.');
    }

    public function showTeam(int $teamId): View
    {
        $team = Team::withTrashed()
            ->with([
                'province',
                'municipality',
                'favoriteField',
                'activeMemberships.user.playerProfile',
                'fields.municipality',
                'receivedRatings.rater.playerProfile',
                'reports.reporter.playerProfile',
            ])
            ->findOrFail($teamId);

        $matches = GameMatch::query()
            ->with(['invitingTeam', 'invitedTeam', 'result'])
            ->where(function ($q) use ($team) {
                $q->where('inviting_team_id', $team->id)
                    ->orWhere('invited_team_id', $team->id);
            })
            ->orderByDesc('scheduled_at')
            ->limit(15)
            ->get();

        $provinces = Province::query()->with(['municipalities' => fn ($q) => $q->where('is_active', true)->orderBy('name')])->orderBy('name')->get();

        return view('admin.teams.show', compact('team', 'matches', 'provinces'));
    }

    public function updateTeam(Request $request, int $teamId): RedirectResponse
    {
        $team = Team::withTrashed()->findOrFail($teamId);
        $validated = $request->validate([
            'name' => ['required', 'string', 'min:2', 'max:120'],
            'province_id' => ['required', 'integer', 'exists:provinces,id'],
            'municipality_id' => ['required', 'integer', 'exists:municipalities,id'],
            'description' => ['required', 'string', 'min:5', 'max:500'],
            'favorite_field_custom' => ['nullable', 'string', 'max:150'],
            'is_official' => ['sometimes', 'boolean'],
        ]);

        $team->forceFill([
            'name' => $validated['name'],
            'province_id' => $validated['province_id'],
            'municipality_id' => $validated['municipality_id'],
            'description' => $validated['description'],
            'favorite_field_custom' => $validated['favorite_field_custom'] ?? null,
            'is_official' => $request->boolean('is_official'),
        ])->save();

        return back()->with('success', "Equipa {$team->name} actualizada com sucesso.");
    }

    public function toggleTeamOfficial(int $teamId): RedirectResponse
    {
        $team = Team::withTrashed()->findOrFail($teamId);
        $team->forceFill(['is_official' => ! $team->is_official])->save();

        return back()->with('success', $team->is_official
            ? "Equipa {$team->name} marcada como Equipa Oficial."
            : "Selo oficial removido da equipa {$team->name}.");
    }

    public function toggleTeamActive(int $teamId): RedirectResponse
    {
        $team = Team::withTrashed()->findOrFail($teamId);
        $memberIds = $team->memberships()->pluck('user_id')->unique()->all();

        if ($team->trashed()) {
            $team->restore();
            foreach ($memberIds as $uid) {
                $this->statisticsService->refreshPlayerCounters((int) $uid);
            }

            return back()->with('success', "Equipa {$team->name} restaurada.");
        }

        $team->delete();
        foreach ($memberIds as $uid) {
            $this->statisticsService->refreshPlayerCounters((int) $uid);
        }

        return back()->with('success', "Equipa {$team->name} desactivada e removida da lista dos jogadores.");
    }

    public function assignTeamAdmin(Request $request, int $teamId): RedirectResponse
    {
        $team = Team::withTrashed()->findOrFail($teamId);
        $validated = $request->validate([
            'email' => ['required', 'email'],
        ]);

        $newAdmin = User::query()
            ->where('email', mb_strtolower(trim($validated['email'])))
            ->where('status', 'active')
            ->first();

        if (! $newAdmin) {
            return back()->withErrors(['email' => 'Nenhum utilizador activo encontrado com esse email.']);
        }

        DB::transaction(function () use ($team, $newAdmin): void {
            if ($team->trashed()) {
                $team->restore();
            }

            $existing = $team->activeMemberships()->where('user_id', $newAdmin->id)->first();
            if ($existing) {
                $existing->forceFill(['role' => 'manager'])->save();
            } else {
                TeamMembership::query()->create([
                    'team_id' => $team->id,
                    'user_id' => $newAdmin->id,
                    'role' => 'manager',
                    'status' => 'active',
                    'joined_at' => now(),
                ]);
            }

            $activeCount = $team->activeMemberships()
                ->whereHas('user', fn ($u) => $u->where('status', 'active'))
                ->count();
            $team->forceFill(['active_players_count' => $activeCount])->save();
            $this->statisticsService->refreshPlayerCounters($newAdmin->id);
        });

        return back()->with('success', "{$newAdmin->email} foi definido como Administrador da equipa {$team->name} (equipa activa).");
    }

    public function forceDeleteTeam(int $teamId): RedirectResponse
    {
        $team = Team::withTrashed()->findOrFail($teamId);
        $name = $team->name;

        DB::transaction(function () use ($team): void {
            $memberIds = $team->memberships()->pluck('user_id')->unique()->all();
            $team->forceDelete();

            foreach ($memberIds as $userId) {
                $this->statisticsService->refreshPlayerCounters((int) $userId);
            }
        });

        return redirect()
            ->route('admin.teams.index')
            ->with('success', "Equipa {$name} eliminada definitivamente da base de dados.");
    }

    // ─── FIELDS ──────────────────────────────────────────────────────────────

    public function fields(Request $request): View
    {
        $query = Field::query()->with(['province', 'municipality', 'team']);

        if ($request->filled('q')) {
            $q = trim((string) $request->string('q'));
            $query->where('name', 'like', "%{$q}%");
        }
        if ($request->filled('province_id')) {
            $query->where('province_id', $request->integer('province_id'));
        }
        if ($request->filled('official')) {
            $query->where('is_verified', $request->boolean('official'));
        }

        $fields = $query->orderByDesc('is_verified')->orderByDesc('created_at')->paginate(20)->withQueryString();
        $provinces = Province::query()->with(['municipalities' => fn ($q) => $q->where('is_active', true)->orderBy('name')])->orderBy('name')->get();

        return view('admin.fields.index', compact('fields', 'provinces'));
    }

    public function storeField(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'min:2', 'max:150'],
            'province_id' => ['required', 'integer', 'exists:provinces,id'],
            'municipality_id' => ['required', 'integer', 'exists:municipalities,id'],
            'address' => ['nullable', 'string', 'max:255'],
            'is_verified' => ['sometimes', 'boolean'],
        ]);

        Field::query()->create([
            'name' => $validated['name'],
            'province_id' => $validated['province_id'],
            'municipality_id' => $validated['municipality_id'],
            'address' => $validated['address'] ?? null,
            'created_by_user_id' => $request->user()->id,
            'is_verified' => $request->boolean('is_verified', true),
        ]);

        return back()->with('success', 'Campo registado com sucesso.');
    }

    public function toggleFieldOfficial(Field $field): RedirectResponse
    {
        $field->forceFill(['is_verified' => ! $field->is_verified])->save();

        return back()->with('success', $field->is_verified
            ? "Campo {$field->name} marcado como Campo Oficial."
            : "Selo oficial removido do campo {$field->name}.");
    }

    public function updateField(Request $request, Field $field): RedirectResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'min:2', 'max:150'],
            'address' => ['nullable', 'string', 'max:255'],
            'is_verified' => ['sometimes', 'boolean'],
        ]);

        $field->forceFill([
            'name' => $validated['name'],
            'address' => $validated['address'] ?? null,
            'is_verified' => $request->boolean('is_verified'),
        ])->save();

        return back()->with('success', "Campo {$field->name} actualizado com sucesso.");
    }

    public function destroyField(Field $field): RedirectResponse
    {
        $name = $field->name;
        $field->delete();

        return back()->with('success', "Campo {$name} eliminado.");
    }

    // ─── MATCHES & RESULT MODERATION ─────────────────────────────────────────

    public function matches(Request $request): View
    {
        $query = GameMatch::query()
            ->with(['invitingTeam', 'invitedTeam', 'result'])
            ->withCount('openParticipants');

        $filter = (string) $request->string('filter', 'all');
        if ($filter === 'contested') {
            $query->whereHas('result', fn ($q) => $q->where('status', 'contested'));
        } elseif ($filter === 'open') {
            $query->where('is_open_for_players', true)->whereIn('status', ['proposed', 'confirmed']);
        } elseif (in_array($filter, GameMatch::STATUSES, true)) {
            $query->where('status', $filter);
        }

        if ($request->filled('q')) {
            $q = trim((string) $request->string('q'));
            $query->where(function ($sub) use ($q) {
                $sub->where('field_name', 'like', "%{$q}%")
                    ->orWhereHas('invitingTeam', fn ($t) => $t->where('name', 'like', "%{$q}%"))
                    ->orWhereHas('invitedTeam', fn ($t) => $t->where('name', 'like', "%{$q}%"));
            });
        }

        $matches = $query->orderByDesc('scheduled_at')->paginate(20)->withQueryString();

        return view('admin.matches.index', compact('matches', 'filter'));
    }

    public function showMatch(GameMatch $match): View
    {
        $match->load([
            'invitingTeam.province',
            'invitingTeam.municipality',
            'invitedTeam.province',
            'invitedTeam.municipality',
            'field',
            'result',
            'goals.player.playerProfile',
            'attendances.user.playerProfile',
            'openParticipants.user.playerProfile',
            'teamRatings.rater.playerProfile',
            'teamRatings.ratedTeam',
            'statusLogs',
        ]);

        return view('admin.matches.show', compact('match'));
    }

    public function resolveMatchResult(Request $request, GameMatch $match): RedirectResponse
    {
        $validated = $request->validate([
            'inviting_team_score' => ['required', 'integer', 'min:0', 'max:99'],
            'invited_team_score' => ['required', 'integer', 'min:0', 'max:99'],
        ]);

        DB::transaction(function () use ($request, $match, $validated): void {
            MatchResult::query()->updateOrCreate(
                ['match_id' => $match->id],
                [
                    'inviting_team_score' => (int) $validated['inviting_team_score'],
                    'invited_team_score' => (int) $validated['invited_team_score'],
                    'submitted_by_team_id' => $match->inviting_team_id,
                    'submitted_by_user_id' => $request->user()->id,
                    'status' => 'confirmed',
                    'confirmed_by_user_id' => $request->user()->id,
                    'confirmed_at' => now(),
                    'stats_applied_at' => now(),
                    'contested_reason' => null,
                    'contested_at' => null,
                ]
            );

            $match->forceFill([
                'status' => 'realized',
                'realized_at' => $match->realized_at ?? now(),
                'is_open_for_players' => false,
            ])->save();

            $this->statisticsService->refreshForFinalizedMatch($match->fresh());
        });

        return back()->with('success', "Resultado oficial do confronto #{$match->id} finalizado pelo administrador.");
    }

    public function cancelMatch(Request $request, GameMatch $match): RedirectResponse
    {
        $match->forceFill([
            'status' => 'cancelled',
            'is_open_for_players' => false,
            'cancellation_reason' => 'Cancelado pela administração Peladeiros.',
            'cancelled_by_user_id' => $request->user()->id,
            'cancelled_at' => now(),
        ])->save();

        return back()->with('success', "Confronto #{$match->id} cancelado.");
    }

    // ─── USERS & PLAYERS ─────────────────────────────────────────────────────

    public function users(Request $request): View
    {
        $query = User::withTrashed()
            ->with(['playerProfile.province', 'playerProfile.municipality'])
            ->withCount('activeMemberships');

        if ($request->filled('q')) {
            $q = trim((string) $request->string('q'));
            $query->where(function ($sub) use ($q) {
                $sub->where('name', 'like', "%{$q}%")
                    ->orWhere('email', 'like', "%{$q}%")
                    ->orWhere('phone_e164', 'like', "%{$q}%")
                    ->orWhereHas('playerProfile', fn ($p) => $p->where('full_name', 'like', "%{$q}%"));
            });
        }
        if ($request->filled('status')) {
            $query->where('status', (string) $request->string('status'));
        }
        if ($request->boolean('admins_only')) {
            $query->where('is_admin', true);
        }

        $users = $query->orderByDesc('is_admin')->orderByDesc('created_at')->paginate(20)->withQueryString();

        return view('admin.users.index', compact('users'));
    }

    public function toggleUserStatus(Request $request, int $userId): RedirectResponse
    {
        $user = User::withTrashed()->findOrFail($userId);
        if ($user->id === $request->user()->id) {
            return back()->withErrors(['user' => 'Não podes suspender a tua própria conta.']);
        }

        if ($user->trashed()) {
            $user->restore();
        }

        $newStatus = $user->status === 'active' ? 'suspended' : 'active';
        $user->forceFill(['status' => $newStatus])->save();
        if ($newStatus === 'suspended') {
            $user->tokens()->delete();
        }

        return back()->with('success', $newStatus === 'active'
            ? 'Conta reactivada com sucesso.'
            : 'Conta suspensa e sessões revogadas.');
    }

    public function toggleUserAdmin(Request $request, int $userId): RedirectResponse
    {
        $user = User::query()->findOrFail($userId);
        if ($user->id === $request->user()->id) {
            return back()->withErrors(['user' => 'Não podes remover a tua própria permissão de admin.']);
        }

        $user->forceFill(['is_admin' => ! $user->is_admin])->save();

        return back()->with('success', $user->is_admin
            ? 'Utilizador promovido a Administrador Geral.'
            : 'Permissão de Administrador Geral removida.');
    }

    // ─── LOCATIONS ───────────────────────────────────────────────────────────

    public function locations(): View
    {
        $provinces = Province::query()
            ->with(['municipalities' => fn ($q) => $q->orderBy('name')])
            ->withCount(['teams', 'playerProfiles'])
            ->orderBy('name')
            ->get();

        return view('admin.locations.index', compact('provinces'));
    }

    public function storeMunicipality(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'province_id' => ['required', 'integer', 'exists:provinces,id'],
            'name' => ['required', 'string', 'min:2', 'max:120'],
        ]);

        Municipality::query()->firstOrCreate(
            [
                'province_id' => $validated['province_id'],
                'name' => trim($validated['name']),
            ],
            ['is_active' => true]
        );

        return back()->with('success', 'Localidade adicionada com sucesso.');
    }

    public function toggleMunicipality(Municipality $municipality): RedirectResponse
    {
        $municipality->forceFill(['is_active' => ! $municipality->is_active])->save();

        return back()->with('success', $municipality->is_active
            ? "Localidade {$municipality->name} activada."
            : "Localidade {$municipality->name} desactivada.");
    }

    // ─── GLOBAL NOTIFICATIONS ────────────────────────────────────────────────

    public function notifications(): View
    {
        $provinces = Province::query()->orderBy('name')->get();

        return view('admin.notifications.index', compact('provinces'));
    }

    public function broadcastNotification(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'title' => ['required', 'string', 'min:3', 'max:120'],
            'body' => ['required', 'string', 'min:5', 'max:400'],
            'province_id' => ['nullable', 'integer', 'exists:provinces,id'],
        ]);

        $query = User::query()->where('status', 'active');
        if (! empty($validated['province_id'])) {
            $provinceId = (int) $validated['province_id'];
            $query->where(function ($q) use ($provinceId) {
                $q->whereHas('playerProfile', fn ($p) => $p->where('province_id', $provinceId))
                    ->orWhereHas('teams', fn ($t) => $t->where('province_id', $provinceId));
            });
        }

        $userIds = $query->pluck('id')->unique()->all();
        $sentCount = 0;
        foreach ($userIds as $userId) {
            try {
                $this->notificationService->notifyUser(
                    userId: (int) $userId,
                    type: 'admin_announcement',
                    title: $validated['title'],
                    body: $validated['body'],
                    data: ['route' => '/notifications'],
                );
                $sentCount++;
            } catch (\Throwable) {
                // Continue sending to remaining users even if one push fails
            }
        }

        return back()->with('success', "Comunicado enviado para {$sentCount} utilizador(es).");
    }

    // ─── TEAM REPORTS (DENÚNCIAS) ────────────────────────────────────────────

    public function reports(Request $request): View
    {
        $status = (string) $request->string('status', 'pending');
        $query = TeamReport::query()
            ->with(['team.province', 'team.municipality', 'reporter.playerProfile', 'reviewer']);

        if (in_array($status, ['pending', 'reviewed', 'resolved', 'dismissed'], true)) {
            $query->where('status', $status);
        }

        $reports = $query->orderByDesc('created_at')->paginate(20)->withQueryString();

        return view('admin.reports.index', compact('reports', 'status'));
    }

    public function updateReport(Request $request, TeamReport $report): RedirectResponse
    {
        $validated = $request->validate([
            'status' => ['required', 'in:pending,reviewed,resolved,dismissed'],
            'admin_notes' => ['nullable', 'string', 'max:500'],
        ]);

        $report->forceFill([
            'status' => $validated['status'],
            'admin_notes' => $validated['admin_notes'] ?? $report->admin_notes,
            'reviewed_by_user_id' => $request->user()->id,
            'reviewed_at' => now(),
        ])->save();

        return back()->with('success', "Denúncia #{$report->id} actualizada com sucesso.");
    }

    // ─── DELETION REQUESTS (48H SLA) ─────────────────────────────────────────

    public function deletionRequests(Request $request): View
    {
        $status = (string) $request->string('status', 'pending');
        $query = DeletionRequest::query()
            ->with(['requester.playerProfile', 'team.province', 'team.municipality', 'reviewer']);

        if (in_array($status, ['pending', 'approved', 'rejected'], true)) {
            $query->where('status', $status);
        }

        $requests = $query->orderBy('due_at')->paginate(20)->withQueryString();

        return view('admin.deletion_requests.index', compact('requests', 'status'));
    }

    public function handleDeletionRequest(Request $request, DeletionRequest $deletionRequest): RedirectResponse
    {
        $validated = $request->validate([
            'action' => ['required', 'in:approve,reject'],
            'admin_notes' => ['nullable', 'string', 'max:500'],
        ]);

        if ($deletionRequest->status !== 'pending') {
            return back()->withErrors(['request' => 'Este pedido já foi processado.']);
        }

        $action = $validated['action'];
        $notes = $validated['admin_notes'] ?? null;

        if ($action === 'approve') {
            DB::transaction(function () use ($request, $deletionRequest, $notes): void {
                if ($deletionRequest->target_type === 'account' && $deletionRequest->requester) {
                    $this->authService->deactivateAccount($deletionRequest->requester);
                } elseif ($deletionRequest->target_type === 'team' && $deletionRequest->team) {
                    $team = $deletionRequest->team;
                    $memberIds = $team->activeMemberships()->pluck('user_id')->unique()->all();
                    GameMatch::query()
                        ->where('status', 'proposed')
                        ->where(function ($q) use ($team) {
                            $q->where('inviting_team_id', $team->id)
                                ->orWhere('invited_team_id', $team->id);
                        })
                        ->update([
                            'status' => 'cancelled',
                            'cancellation_reason' => 'Equipa eliminada após pedido aprovado.',
                            'cancelled_at' => now(),
                        ]);
                    $team->activeMemberships()->update(['status' => 'removed', 'ended_at' => now()]);
                    if (! $team->trashed()) {
                        $team->delete();
                    }
                    foreach ($memberIds as $uid) {
                        $this->statisticsService->refreshPlayerCounters((int) $uid);
                    }
                }

                $deletionRequest->forceFill([
                    'status' => 'approved',
                    'admin_notes' => $notes,
                    'reviewed_by_user_id' => $request->user()->id,
                    'reviewed_at' => now(),
                ])->save();
            });

            return back()->with('success', "Pedido #{$deletionRequest->id} aprovado e eliminação concluída com segurança.");
        }

        $deletionRequest->forceFill([
            'status' => 'rejected',
            'admin_notes' => $notes,
            'reviewed_by_user_id' => $request->user()->id,
            'reviewed_at' => now(),
        ])->save();

        if ($deletionRequest->requester && ! $deletionRequest->requester->trashed()) {
            try {
                $this->notificationService->notifyUser(
                    userId: $deletionRequest->requester->id,
                    type: 'deletion_request_rejected',
                    title: 'Pedido de eliminação recusado',
                    body: $notes ?: 'O teu pedido de eliminação foi analisado e recusado pela administração.',
                    data: ['route' => '/notifications'],
                );
            } catch (\Throwable) {
            }
        }

        return back()->with('success', "Pedido #{$deletionRequest->id} recusado.");
    }

    // ─── APP DISTRIBUTION & UPDATE NOTICE ────────────────────────────────────

    public function appSettings(): View
    {
        $config = AppSetting::appDistributionConfig();

        return view('admin.app_settings.index', compact('config'));
    }

    public function updateAppSettings(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'app_store_url' => ['nullable', 'url', 'max:500'],
            'google_play_url' => ['nullable', 'url', 'max:500'],
            'update_notice_enabled' => ['nullable', 'boolean'],
            'update_notice_force' => ['nullable', 'boolean'],
            'update_notice_version' => ['nullable', 'string', 'max:40'],
            'update_notice_title' => ['nullable', 'string', 'max:120'],
            'update_notice_message' => ['nullable', 'string', 'max:500'],
        ]);

        AppSetting::setValue(AppSetting::KEY_APP_STORE_URL, trim((string) ($validated['app_store_url'] ?? '')) ?: null);
        AppSetting::setValue(AppSetting::KEY_GOOGLE_PLAY_URL, trim((string) ($validated['google_play_url'] ?? '')) ?: null);
        AppSetting::setValue(AppSetting::KEY_UPDATE_ENABLED, $request->boolean('update_notice_enabled') ? '1' : '0');
        AppSetting::setValue(AppSetting::KEY_UPDATE_FORCE, $request->boolean('update_notice_force') ? '1' : '0');
        AppSetting::setValue(AppSetting::KEY_UPDATE_VERSION, trim((string) ($validated['update_notice_version'] ?? '')) ?: null);
        AppSetting::setValue(AppSetting::KEY_UPDATE_TITLE, trim((string) ($validated['update_notice_title'] ?? '')) ?: null);
        AppSetting::setValue(AppSetting::KEY_UPDATE_MESSAGE, trim((string) ($validated['update_notice_message'] ?? '')) ?: null);

        return back()->with('success', 'Configurações das lojas e aviso de atualização guardadas com sucesso.');
    }
}

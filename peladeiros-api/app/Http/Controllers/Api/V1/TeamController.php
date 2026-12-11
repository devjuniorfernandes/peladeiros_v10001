<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Team\StoreTeamRequest;
use App\Http\Requests\Api\V1\Team\UpdateTeamRequest;
use App\Http\Resources\Api\V1\MatchResource;
use App\Http\Resources\Api\V1\PlayerProfileResource;
use App\Http\Resources\Api\V1\TeamResource;
use App\Models\GameMatch;
use App\Models\Team;
use App\Models\TeamMembership;
use App\Models\TeamMembershipRequest;
use App\Models\TeamReport;
use App\Models\User;
use App\Services\MembershipService;
use App\Services\StatisticsService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class TeamController extends Controller
{
    public function __construct(
        private readonly StatisticsService $statisticsService,
        private readonly MembershipService $membershipService,
    ) {}

    public function myTeams(Request $request): JsonResponse
    {
        $user = $request->user();

        $managed = $user->managedTeams()->with(['province', 'municipality', 'favoriteField'])->get();
        $memberOnly = $user->teams()
            ->wherePivot('role', 'member')
            ->with(['province', 'municipality', 'favoriteField'])
            ->get();

        return response()->json([
            'data' => [
                'managed_teams' => TeamResource::collection($managed),
                'member_teams' => TeamResource::collection($memberOnly),
            ],
        ]);
    }

    public function store(StoreTeamRequest $request): JsonResponse
    {
        $user = $request->user();
        $data = $request->validated();

        $team = DB::transaction(function () use ($user, $data): Team {
            $adminName = isset($data['admin_name']) ? trim((string) $data['admin_name']) : null;
            unset($data['admin_name']);

            $baseSlug = Str::slug($data['name']) ?: 'equipa';
            $slug = $baseSlug.'-'.Str::lower(Str::random(5));

            $team = Team::query()->create([
                ...$data,
                'created_by_user_id' => $user->id,
                'slug' => $slug,
                'active_players_count' => 1,
            ]);

            TeamMembership::query()->create([
                'team_id' => $team->id,
                'user_id' => $user->id,
                'role' => 'manager',
                'status' => 'active',
                'joined_at' => now(),
            ]);

            $userUpdates = [];
            if ($adminName !== null && $adminName !== '' && ! $user->playerProfile) {
                $userUpdates['name'] = $adminName;
            }
            if ($user->onboarding_completed_at === null) {
                $userUpdates['onboarding_completed_at'] = now();
            }
            if (! empty($userUpdates)) {
                $user->forceFill($userUpdates)->save();
            }

            $this->statisticsService->refreshPlayerCounters($user->id);

            return $team->load(['province', 'municipality', 'favoriteField']);
        });

        return response()->json([
            'data' => new TeamResource($team),
            'message' => 'Equipa criada com sucesso.',
        ], 201);
    }

    public function show(Request $request, Team $team): JsonResponse
    {
        $team->load(['province', 'municipality', 'favoriteField']);
        $user = $request->user();

        $membership = $user->activeMemberships()->where('team_id', $team->id)->first();
        $viewerRole = $membership?->role ?? 'none';

        $pendingRequest = TeamMembershipRequest::query()
            ->where('team_id', $team->id)
            ->where('player_user_id', $user->id)
            ->where('status', 'pending')
            ->first();

        $upcomingMatch = GameMatch::query()
            ->with(['invitingTeam', 'invitedTeam', 'result'])
            ->whereIn('status', ['confirmed', 'proposed'])
            ->where('scheduled_at', '>=', now())
            ->whereDoesntHave('result', fn ($q) => $q->where('status', 'confirmed'))
            ->where(function ($q) use ($team) {
                $q->where('inviting_team_id', $team->id)
                    ->orWhere('invited_team_id', $team->id);
            })
            ->orderBy('scheduled_at')
            ->first();

        return response()->json([
            'data' => [
                ...(new TeamResource($team))->toArray($request),
                'viewer_context' => [
                    'role' => $viewerRole,
                    'can_manage' => $viewerRole === 'manager',
                    'can_request_join' => $viewerRole === 'none' && $pendingRequest === null,
                    'pending_request_status' => $pendingRequest?->status,
                    'pending_request_direction' => $pendingRequest?->direction,
                ],
                'upcoming_match' => $upcomingMatch ? new MatchResource($upcomingMatch) : null,
            ],
        ]);
    }

    public function update(UpdateTeamRequest $request, Team $team): JsonResponse
    {
        Gate::authorize('update', $team);

        $team->fill($request->validated())->save();

        return response()->json([
            'data' => new TeamResource($team->fresh(['province', 'municipality', 'favoriteField'])),
            'message' => 'Equipa actualizada com sucesso.',
        ]);
    }

    public function destroy(Team $team): JsonResponse
    {
        Gate::authorize('update', $team);

        DB::transaction(function () use ($team): void {
            $memberUserIds = $team->activeMemberships()->pluck('user_id')->all();

            GameMatch::query()
                ->where('status', 'proposed')
                ->where(function ($q) use ($team) {
                    $q->where('inviting_team_id', $team->id)
                        ->orWhere('invited_team_id', $team->id);
                })
                ->update([
                    'status' => 'cancelled',
                    'cancellation_reason' => 'Equipa desactivada pelo administrador.',
                    'cancelled_at' => now(),
                ]);

            $team->activeMemberships()->update([
                'status' => 'removed',
                'ended_at' => now(),
            ]);

            $team->delete();

            foreach ($memberUserIds as $userId) {
                $this->statisticsService->refreshPlayerCounters($userId);
            }
        });

        return response()->json(null, 204);
    }

    public function uploadEmblem(Request $request, Team $team): JsonResponse
    {
        Gate::authorize('update', $team);

        $request->validate([
            'emblem' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:5120'],
        ]);

        if ($team->emblem_path) {
            Storage::disk('public')->delete($team->emblem_path);
        }

        $file = $request->file('emblem');
        $path = $file->storeAs('teams/emblems', Str::uuid().'.'.$file->extension(), 'public');
        $team->forceFill(['emblem_path' => $path])->save();

        return response()->json([
            'data' => new TeamResource($team->fresh(['province', 'municipality', 'favoriteField'])),
            'message' => 'Emblema actualizado com sucesso.',
        ]);
    }

    public function uploadCover(Request $request, Team $team): JsonResponse
    {
        Gate::authorize('update', $team);

        $request->validate([
            'cover' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:5120'],
        ]);

        if ($team->cover_path) {
            Storage::disk('public')->delete($team->cover_path);
        }

        $file = $request->file('cover');
        $path = $file->storeAs('teams/covers', Str::uuid().'.'.$file->extension(), 'public');
        $team->forceFill(['cover_path' => $path])->save();

        return response()->json([
            'data' => new TeamResource($team->fresh(['province', 'municipality', 'favoriteField'])),
            'message' => 'Foto de capa actualizada com sucesso.',
        ]);
    }

    public function players(Request $request, Team $team): JsonResponse
    {
        $query = $team->activeMemberships()
            ->whereHas('user', fn ($q) => $q->where('status', 'active'))
            ->with(['user.playerProfile.province', 'user.playerProfile.municipality']);

        if ($request->filled('q')) {
            $term = trim((string) $request->string('q'));
            $query->whereHas('user.playerProfile', function ($q) use ($term) {
                $q->where('full_name', 'like', "%{$term}%")
                    ->orWhere('position', 'like', "%{$term}%");
            });
        }

        $members = $query->orderByRaw("CASE WHEN role = 'manager' THEN 0 ELSE 1 END")
            ->orderBy('jersey_number')
            ->get()
            ->filter(fn (TeamMembership $membership) => $membership->user !== null)
            ->values()
            ->map(function (TeamMembership $membership) {
                $profile = $membership->user?->playerProfile;

                return [
                    'membership_id' => $membership->id,
                    'user_id' => $membership->user_id,
                    'role' => $membership->role,
                    'jersey_number' => $membership->jersey_number,
                    'joined_at' => $membership->joined_at?->toIso8601String(),
                    'player_profile' => $profile ? new PlayerProfileResource($profile) : [
                        'user_id' => $membership->user_id,
                        'full_name' => $membership->user?->name ?? $membership->user?->phone_e164 ?? 'Jogador',
                    ],
                ];
            });

        return response()->json(['data' => $members]);
    }

    public function updatePlayer(Request $request, Team $team, User $user): JsonResponse
    {
        Gate::authorize('manageRoster', $team);

        $validated = $request->validate([
            'jersey_number' => ['nullable', 'integer', 'min:1', 'max:99'],
            'role' => ['sometimes', 'in:manager,member'],
        ]);

        $membership = $team->activeMemberships()->where('user_id', $user->id)->firstOrFail();

        if (isset($validated['role']) && $validated['role'] === 'member' && $membership->role === 'manager' && $team->activeManagers()->count() <= 1) {
            return response()->json([
                'message' => 'A equipa deve ter pelo menos um gestor activo.',
                'error_code' => 'LAST_MANAGER_REQUIRED',
            ], 422);
        }

        $membership->fill($validated)->save();

        return response()->json([
            'data' => [
                'membership_id' => $membership->id,
                'user_id' => $membership->user_id,
                'role' => $membership->role,
                'jersey_number' => $membership->jersey_number,
            ],
            'message' => 'Membro actualizado com sucesso.',
        ]);
    }

    public function removePlayer(Team $team, User $user): JsonResponse
    {
        Gate::authorize('manageRoster', $team);

        $this->membershipService->removeMember($team, $user);

        return response()->json(null, 204);
    }

    public function leave(Request $request, Team $team): JsonResponse
    {
        $this->membershipService->leaveTeam($team, $request->user());

        return response()->json(null, 204);
    }

    public function matches(Team $team): JsonResponse
    {
        $matches = GameMatch::query()
            ->with(['invitingTeam', 'invitedTeam', 'result'])
            ->where('status', 'realized')
            ->whereHas('result', fn ($q) => $q->where('status', 'confirmed'))
            ->where(function ($q) use ($team) {
                $q->where('inviting_team_id', $team->id)
                    ->orWhere('invited_team_id', $team->id);
            })
            ->orderByDesc('scheduled_at')
            ->paginate(20);

        return response()->json([
            'data' => [
                'summary' => [
                    'wins' => $team->wins_count,
                    'draws' => $team->draws_count,
                    'losses' => $team->losses_count,
                ],
                'matches' => MatchResource::collection($matches->items()),
            ],
            'meta' => [
                'current_page' => $matches->currentPage(),
                'per_page' => $matches->perPage(),
                'total' => $matches->total(),
                'last_page' => $matches->lastPage(),
            ],
        ]);
    }

    public function report(Request $request, Team $team): JsonResponse
    {
        $user = $request->user();

        if ($user->isManagerOf($team->id)) {
            return response()->json([
                'message' => 'Não podes denunciar uma equipa que tu próprio administras.',
                'error_code' => 'CANNOT_REPORT_OWN_TEAM',
            ], 422);
        }

        $validated = $request->validate([
            'reason' => ['required', 'string', 'in:'.implode(',', array_keys(TeamReport::REASONS))],
            'description' => ['nullable', 'string', 'max:600'],
        ]);

        $alreadyPending = TeamReport::query()
            ->where('team_id', $team->id)
            ->where('reporter_user_id', $user->id)
            ->where('status', 'pending')
            ->exists();

        if ($alreadyPending) {
            return response()->json([
                'message' => 'Já enviaste uma denúncia pendente para esta equipa. A nossa equipa está a analisar.',
                'error_code' => 'REPORT_ALREADY_PENDING',
            ], 422);
        }

        $report = TeamReport::query()->create([
            'team_id' => $team->id,
            'reporter_user_id' => $user->id,
            'reason' => $validated['reason'],
            'description' => isset($validated['description']) && trim($validated['description']) !== ''
                ? trim($validated['description'])
                : null,
            'status' => 'pending',
        ]);

        return response()->json([
            'data' => [
                'id' => $report->id,
                'team_id' => $report->team_id,
                'reason' => $report->reason,
                'status' => $report->status,
            ],
            'message' => 'Denúncia enviada com sucesso. A administração irá analisar o caso.',
        ], 201);
    }
}

<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\MatchResource;
use App\Http\Resources\Api\V1\TeamResource;
use App\Models\GameMatch;
use App\Models\Team;
use App\Models\TeamMembershipRequest;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class HomeController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user()->load('playerProfile');
        $teamIds = $user->activeMemberships()->pluck('team_id')->all();
        $managedTeamIds = $user->activeMemberships()->where('role', 'manager')->pluck('team_id')->all();

        $upcomingMatch = null;
        $matchesAwaitingResult = collect();
        if (! empty($teamIds)) {
            $upcomingMatch = GameMatch::query()
                ->with(['invitingTeam', 'invitedTeam', 'result'])
                ->whereIn('status', ['confirmed', 'proposed'])
                ->where('scheduled_at', '>=', now())
                ->whereDoesntHave('result', fn ($q) => $q->where('status', 'confirmed'))
                ->where(function ($q) use ($teamIds) {
                    $q->whereIn('inviting_team_id', $teamIds)
                        ->orWhereIn('invited_team_id', $teamIds);
                })
                ->orderBy('scheduled_at')
                ->first();

            $matchesAwaitingResult = GameMatch::query()
                ->with(['invitingTeam', 'invitedTeam', 'result'])
                ->where('status', 'confirmed')
                ->where(function ($q) use ($teamIds) {
                    $q->whereIn('inviting_team_id', $teamIds)
                        ->orWhereIn('invited_team_id', $teamIds);
                })
                ->where(function ($q) {
                    $q->where(function ($sub) {
                        $sub->where('scheduled_at', '<=', now())
                            ->whereDoesntHave('result');
                    })->orWhereHas('result', fn ($r) => $r->whereIn('status', ['submitted', 'contested']));
                })
                ->orderByDesc('scheduled_at')
                ->limit(5)
                ->get();
        }

        $pendingPlayerInvitations = TeamMembershipRequest::query()
            ->where('player_user_id', $user->id)
            ->where('direction', 'team_to_player')
            ->where('status', 'pending')
            ->count();

        $pendingTeamJoinRequests = empty($managedTeamIds) ? 0 : TeamMembershipRequest::query()
            ->whereIn('team_id', $managedTeamIds)
            ->where('direction', 'player_to_team')
            ->where('status', 'pending')
            ->count();

        $pendingMatchInvitations = empty($managedTeamIds) ? 0 : GameMatch::query()
            ->whereIn('invited_team_id', $managedTeamIds)
            ->where('status', 'proposed')
            ->count();

        $joinedOpenMatches = GameMatch::query()
            ->with(['invitingTeam', 'invitedTeam', 'result'])
            ->withCount('openParticipants')
            ->whereIn('status', ['proposed', 'confirmed'])
            ->where('scheduled_at', '>=', now())
            ->whereDoesntHave('result')
            ->whereHas('openParticipants', fn ($q) => $q->where('user_id', $user->id))
            ->orderBy('scheduled_at')
            ->limit(5)
            ->get();

        $provinceId = $request->filled('province_id')
            ? $request->integer('province_id')
            : $user->playerProfile?->province_id;
        $municipalityId = $request->filled('municipality_id')
            ? $request->integer('municipality_id')
            : ($request->filled('province_id') ? null : $user->playerProfile?->municipality_id);

        if (! $provinceId && ! empty($teamIds)) {
            $firstTeam = Team::query()->whereIn('id', $teamIds)->first(['province_id', 'municipality_id']);
            $provinceId = $firstTeam?->province_id;
            $municipalityId = $firstTeam?->municipality_id;
        }

        $localTeamsQuery = Team::query()
            ->whereHas('activeManagers', fn ($m) => $m->whereHas('user', fn ($u) => $u->where('status', 'active')))
            ->with(['province', 'municipality', 'favoriteField']);
        if ($provinceId) {
            $localTeamsQuery->where('province_id', $provinceId);
            if ($municipalityId) {
                $localTeamsQuery->orderByRaw('CASE WHEN municipality_id = ? THEN 0 ELSE 1 END', [$municipalityId]);
            }
        }
        $localTeams = $localTeamsQuery->orderByDesc('matches_count')->limit(8)->get();

        return response()->json([
            'data' => [
                'upcoming_match' => $upcomingMatch ? new MatchResource($upcomingMatch) : null,
                'matches_awaiting_result' => MatchResource::collection($matchesAwaitingResult),
                'joined_open_matches' => MatchResource::collection($joinedOpenMatches),
                'pending_counts' => [
                    'team_invitations' => $pendingPlayerInvitations,
                    'team_join_requests' => $pendingTeamJoinRequests,
                    'match_invitations' => $pendingMatchInvitations,
                    'unread_notifications' => $user->appNotifications()->whereNull('read_at')->count(),
                    'first_managed_team_id' => $managedTeamIds[0] ?? null,
                ],
                'recommended_teams' => TeamResource::collection($localTeams),
            ],
        ]);
    }
}

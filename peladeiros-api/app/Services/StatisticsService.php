<?php

namespace App\Services;

use App\Models\GameMatch;
use App\Models\MatchGoal;
use App\Models\PlayerProfile;
use App\Models\Team;
use App\Models\TeamMembership;

class StatisticsService
{
    public function refreshTeamCounters(int $teamId): void
    {
        $team = Team::query()->find($teamId);
        if (! $team) {
            return;
        }

        $activePlayers = TeamMembership::query()
            ->where('team_id', $teamId)
            ->where('status', 'active')
            ->whereHas('user', fn ($u) => $u->where('status', 'active'))
            ->count();

        $confirmedMatches = GameMatch::query()
            ->with('result')
            ->where('status', 'realized')
            ->where(function ($q) use ($teamId) {
                $q->where('inviting_team_id', $teamId)
                    ->orWhere('invited_team_id', $teamId);
            })
            ->whereHas('result', fn ($q) => $q->where('status', 'confirmed'))
            ->get();

        $wins = 0;
        $draws = 0;
        $losses = 0;

        foreach ($confirmedMatches as $match) {
            $result = $match->result;
            if (! $result) {
                continue;
            }

            $isInviting = $match->inviting_team_id === $teamId;
            $teamScore = $isInviting ? $result->inviting_team_score : $result->invited_team_score;
            $oppScore = $isInviting ? $result->invited_team_score : $result->inviting_team_score;

            if ($teamScore > $oppScore) {
                $wins++;
            } elseif ($teamScore === $oppScore) {
                $draws++;
            } else {
                $losses++;
            }
        }

        $team->forceFill([
            'active_players_count' => $activePlayers,
            'matches_count' => $confirmedMatches->count(),
            'wins_count' => $wins,
            'draws_count' => $draws,
            'losses_count' => $losses,
        ])->save();
    }

    public function refreshPlayerCounters(int $userId): void
    {
        $profile = PlayerProfile::query()->where('user_id', $userId)->first();
        if (! $profile) {
            return;
        }

        $activeTeamIds = TeamMembership::query()
            ->where('user_id', $userId)
            ->where('status', 'active')
            ->whereHas('team', function ($t) {
                $t->whereHas('activeMemberships', function ($m) {
                    $m->where('role', 'manager')
                        ->whereHas('user', fn ($u) => $u->where('status', 'active'));
                });
            })
            ->pluck('team_id')
            ->all();

        $allMemberTeamIds = TeamMembership::query()
            ->where('user_id', $userId)
            ->pluck('team_id')
            ->unique()
            ->all();

        $matchesCount = 0;
        if (! empty($allMemberTeamIds)) {
            $matchesCount = GameMatch::query()
                ->where('status', 'realized')
                ->whereHas('result', fn ($q) => $q->where('status', 'confirmed'))
                ->where(function ($q) use ($allMemberTeamIds) {
                    $q->whereIn('inviting_team_id', $allMemberTeamIds)
                        ->orWhereIn('invited_team_id', $allMemberTeamIds);
                })
                ->count();
        }

        $goalsCount = (int) MatchGoal::query()
            ->where('player_user_id', $userId)
            ->whereHas('match', function ($q) {
                $q->where('status', 'realized')
                    ->whereHas('result', fn ($r) => $r->where('status', 'confirmed'));
            })
            ->sum('goals_count');

        $profile->forceFill([
            'active_teams_count' => count($activeTeamIds),
            'matches_count' => $matchesCount,
            'goals_count' => $goalsCount,
        ])->save();
    }

    public function refreshForFinalizedMatch(GameMatch $match): void
    {
        $this->refreshTeamCounters($match->inviting_team_id);
        $this->refreshTeamCounters($match->invited_team_id);

        $affectedUserIds = TeamMembership::query()
            ->whereIn('team_id', [$match->inviting_team_id, $match->invited_team_id])
            ->where('status', 'active')
            ->pluck('user_id')
            ->merge($match->goals()->pluck('player_user_id'))
            ->unique()
            ->all();

        foreach ($affectedUserIds as $userId) {
            $this->refreshPlayerCounters((int) $userId);
        }
    }
}

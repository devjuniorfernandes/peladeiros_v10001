<?php

namespace App\Policies;

use App\Models\GameMatch;
use App\Models\User;

class MatchPolicy
{
    public function accept(User $user, GameMatch $match): bool
    {
        return $user->isManagerOf($match->invited_team_id);
    }

    public function reject(User $user, GameMatch $match): bool
    {
        return $user->isManagerOf($match->invited_team_id);
    }

    public function cancel(User $user, GameMatch $match): bool
    {
        return $user->isManagerOf($match->inviting_team_id)
            || $user->isManagerOf($match->invited_team_id);
    }

    public function submitResult(User $user, GameMatch $match): bool
    {
        return $user->isManagerOf($match->inviting_team_id)
            || $user->isManagerOf($match->invited_team_id);
    }

    public function reviewResult(User $user, GameMatch $match): bool
    {
        $result = $match->result;
        if (! $result) {
            return false;
        }

        $opposingTeamId = $result->submitted_by_team_id === $match->inviting_team_id
            ? $match->invited_team_id
            : $match->inviting_team_id;

        return $user->isManagerOf($opposingTeamId);
    }
}

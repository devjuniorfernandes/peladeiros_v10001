<?php

namespace App\Policies;

use App\Models\TeamMembershipRequest;
use App\Models\User;

class MembershipRequestPolicy
{
    public function respond(User $user, TeamMembershipRequest $request): bool
    {
        if ($request->direction === 'player_to_team') {
            return $user->isManagerOf($request->team_id);
        }

        return $request->player_user_id === $user->id;
    }

    public function cancel(User $user, TeamMembershipRequest $request): bool
    {
        if ($request->direction === 'player_to_team') {
            return $request->player_user_id === $user->id;
        }

        return $user->isManagerOf($request->team_id);
    }
}

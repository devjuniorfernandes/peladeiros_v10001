<?php

namespace App\Services;

use App\Models\Team;
use App\Models\TeamMembership;
use App\Models\TeamMembershipRequest;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;
use Symfony\Component\HttpKernel\Exception\UnprocessableEntityHttpException;

class MembershipService
{
    public function __construct(
        private readonly StatisticsService $statisticsService,
        private readonly NotificationService $notificationService,
    ) {}

    public function requestToJoinTeam(User $player, Team $team, ?string $message = null): TeamMembershipRequest
    {
        if ($player->isActiveMemberOf($team)) {
            throw new ConflictHttpException('Já fazes parte desta equipa.');
        }

        $existingPending = TeamMembershipRequest::query()
            ->where('team_id', $team->id)
            ->where('player_user_id', $player->id)
            ->where('status', 'pending')
            ->exists();

        if ($existingPending) {
            throw new ConflictHttpException('Já existe um pedido ou convite pendente com esta equipa.');
        }

        $request = TeamMembershipRequest::query()->create([
            'team_id' => $team->id,
            'player_user_id' => $player->id,
            'initiated_by_user_id' => $player->id,
            'direction' => 'player_to_team',
            'status' => 'pending',
            'message' => $message,
        ]);

        $playerName = $player->playerProfile?->full_name ?? $player->phone_e164;

        $this->notificationService->notifyTeamManagers(
            team: $team,
            type: 'membership_request_received',
            title: 'Novo pedido de adesão',
            body: "{$playerName} solicitou entrar no {$team->name}.",
            data: [
                'entity_type' => 'team',
                'entity_id' => (string) $team->id,
                'route' => "/teams/{$team->id}/roster?tab=pedidos",
            ],
        );

        return $request->load(['team.province', 'team.municipality', 'player.playerProfile']);
    }

    public function invitePlayerToTeam(User $manager, Team $team, User $player, ?string $message = null): TeamMembershipRequest
    {
        if ($player->isActiveMemberOf($team)) {
            throw new ConflictHttpException('Este jogador já é membro activo da equipa.');
        }

        $existingPending = TeamMembershipRequest::query()
            ->where('team_id', $team->id)
            ->where('player_user_id', $player->id)
            ->where('status', 'pending')
            ->exists();

        if ($existingPending) {
            throw new ConflictHttpException('Já existe um convite ou solicitação pendente para este jogador.');
        }

        $invitation = TeamMembershipRequest::query()->create([
            'team_id' => $team->id,
            'player_user_id' => $player->id,
            'initiated_by_user_id' => $manager->id,
            'direction' => 'team_to_player',
            'status' => 'pending',
            'message' => $message,
        ]);

        $this->notificationService->notifyUser(
            userId: $player->id,
            type: 'team_invitation_received',
            title: 'Novo convite de equipa',
            body: "{$team->name} convidou-te para integrar o plantel.",
            data: [
                'entity_type' => 'membership_request',
                'entity_id' => (string) $invitation->id,
                'route' => '/invitations?tab=convites',
            ],
        );

        return $invitation->load(['team.province', 'team.municipality', 'player.playerProfile']);
    }

    public function acceptRequest(User $actor, TeamMembershipRequest $membershipRequest): TeamMembershipRequest
    {
        if ($membershipRequest->status !== 'pending') {
            throw new UnprocessableEntityHttpException('Apenas pedidos pendentes podem ser aceites.');
        }

        return DB::transaction(function () use ($actor, $membershipRequest): TeamMembershipRequest {
            $membershipRequest->forceFill([
                'status' => 'accepted',
                'responded_by_user_id' => $actor->id,
                'responded_at' => now(),
            ])->save();

            $alreadyActive = TeamMembership::query()
                ->where('team_id', $membershipRequest->team_id)
                ->where('user_id', $membershipRequest->player_user_id)
                ->where('status', 'active')
                ->exists();

            if (! $alreadyActive) {
                TeamMembership::query()->create([
                    'team_id' => $membershipRequest->team_id,
                    'user_id' => $membershipRequest->player_user_id,
                    'role' => 'member',
                    'status' => 'active',
                    'joined_at' => now(),
                ]);
            }

            $this->statisticsService->refreshTeamCounters($membershipRequest->team_id);
            $this->statisticsService->refreshPlayerCounters($membershipRequest->player_user_id);

            $team = $membershipRequest->team;
            if ($membershipRequest->direction === 'player_to_team') {
                $this->notificationService->notifyUser(
                    userId: $membershipRequest->player_user_id,
                    type: 'membership_accepted',
                    title: 'Solicitação aceite!',
                    body: "Agora fazes parte do {$team->name}.",
                    data: [
                        'entity_type' => 'team',
                        'entity_id' => (string) $team->id,
                        'route' => "/teams/{$team->id}",
                    ],
                );
            } else {
                $playerName = $membershipRequest->player->playerProfile?->full_name ?? $membershipRequest->player->phone_e164;
                $this->notificationService->notifyTeamManagers(
                    team: $team,
                    type: 'membership_accepted',
                    title: 'Convite aceite!',
                    body: "{$playerName} aceitou integrar o {$team->name}.",
                    data: [
                        'entity_type' => 'team',
                        'entity_id' => (string) $team->id,
                        'route' => "/teams/{$team->id}",
                    ],
                );
            }

            return $membershipRequest->fresh(['team.province', 'team.municipality', 'player.playerProfile']);
        });
    }

    public function rejectRequest(User $actor, TeamMembershipRequest $membershipRequest): TeamMembershipRequest
    {
        if ($membershipRequest->status !== 'pending') {
            throw new UnprocessableEntityHttpException('Apenas pedidos pendentes podem ser recusados.');
        }

        $membershipRequest->forceFill([
            'status' => 'rejected',
            'responded_by_user_id' => $actor->id,
            'responded_at' => now(),
        ])->save();

        $team = $membershipRequest->team;
        if ($membershipRequest->direction === 'player_to_team') {
            $this->notificationService->notifyUser(
                userId: $membershipRequest->player_user_id,
                type: 'membership_rejected',
                title: 'Actualização da solicitação',
                body: "A tua solicitação para o {$team->name} não foi aceite.",
                data: [
                    'entity_type' => 'membership_request',
                    'entity_id' => (string) $membershipRequest->id,
                    'route' => '/invitations?tab=solicitacoes',
                ],
            );
        } else {
            $playerName = $membershipRequest->player->playerProfile?->full_name ?? $membershipRequest->player->phone_e164;
            $this->notificationService->notifyTeamManagers(
                team: $team,
                type: 'membership_rejected',
                title: 'Convite recusado',
                body: "{$playerName} recusou o convite para o {$team->name}.",
                data: [
                    'entity_type' => 'team',
                    'entity_id' => (string) $team->id,
                    'route' => "/teams/{$team->id}",
                ],
            );
        }

        return $membershipRequest->fresh(['team.province', 'team.municipality', 'player.playerProfile']);
    }

    public function cancelRequest(User $actor, TeamMembershipRequest $membershipRequest): TeamMembershipRequest
    {
        if ($membershipRequest->status !== 'pending') {
            throw new UnprocessableEntityHttpException('Apenas pedidos pendentes podem ser cancelados.');
        }

        $membershipRequest->forceFill([
            'status' => 'cancelled',
            'responded_by_user_id' => $actor->id,
            'responded_at' => now(),
        ])->save();

        return $membershipRequest->fresh(['team.province', 'team.municipality', 'player.playerProfile']);
    }

    public function removeMember(Team $team, User $member): void
    {
        $membership = TeamMembership::query()
            ->where('team_id', $team->id)
            ->where('user_id', $member->id)
            ->where('status', 'active')
            ->first();

        if (! $membership) {
            throw new UnprocessableEntityHttpException('Este jogador não é membro activo da equipa.');
        }

        if ($membership->role === 'manager' && $team->activeManagers()->count() <= 1) {
            throw new UnprocessableEntityHttpException('Não é possível remover o único gestor da equipa.');
        }

        $membership->forceFill([
            'status' => 'removed',
            'ended_at' => now(),
        ])->save();

        $this->statisticsService->refreshTeamCounters($team->id);
        $this->statisticsService->refreshPlayerCounters($member->id);
    }

    public function leaveTeam(Team $team, User $user): void
    {
        $membership = TeamMembership::query()
            ->where('team_id', $team->id)
            ->where('user_id', $user->id)
            ->where('status', 'active')
            ->first();

        if (! $membership) {
            throw new UnprocessableEntityHttpException('Não pertences a esta equipa.');
        }

        if ($membership->role === 'manager' && $team->activeManagers()->count() <= 1) {
            throw new UnprocessableEntityHttpException('Promove outro gestor antes de sair da equipa.');
        }

        $membership->forceFill([
            'status' => 'left',
            'ended_at' => now(),
        ])->save();

        $this->statisticsService->refreshTeamCounters($team->id);
        $this->statisticsService->refreshPlayerCounters($user->id);
    }
}

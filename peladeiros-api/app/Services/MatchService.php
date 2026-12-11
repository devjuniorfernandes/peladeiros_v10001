<?php

namespace App\Services;

use App\Models\Field;
use App\Models\GameMatch;
use App\Models\MatchAttendance;
use App\Models\MatchGoal;
use App\Models\MatchOpenParticipant;
use App\Models\MatchResult;
use App\Models\MatchStatusLog;
use App\Models\MatchTeamRating;
use App\Models\Team;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;
use Symfony\Component\HttpKernel\Exception\UnprocessableEntityHttpException;

class MatchService
{
    public function __construct(
        private readonly StatisticsService $statisticsService,
        private readonly NotificationService $notificationService,
    ) {}

    /**
     * @param  array<string, mixed>  $data
     */
    public function createMatch(User $actor, array $data): GameMatch
    {
        $invitingTeam = Team::query()->findOrFail($data['inviting_team_id']);
        $invitedTeam = Team::query()->findOrFail($data['invited_team_id']);

        if ($invitingTeam->id === $invitedTeam->id) {
            throw new UnprocessableEntityHttpException('Uma equipa não pode marcar partida contra si própria.');
        }

        $fieldId = $data['field_id'] ?? null;
        $fieldName = $data['field_name'] ?? null;

        if ($fieldId) {
            $field = Field::query()->findOrFail($fieldId);
            $fieldName = $fieldName ?: $field->name;
        }

        $scheduledAt = Carbon::parse($data['match_date'].' '.$data['match_time']);

        return DB::transaction(function () use ($actor, $invitingTeam, $invitedTeam, $fieldId, $fieldName, $data, $scheduledAt): GameMatch {
            $match = GameMatch::query()->create([
                'inviting_team_id' => $invitingTeam->id,
                'invited_team_id' => $invitedTeam->id,
                'created_by_user_id' => $actor->id,
                'field_id' => $fieldId,
                'field_name' => $fieldName,
                'match_date' => $data['match_date'],
                'match_time' => $data['match_time'],
                'scheduled_at' => $scheduledAt,
                'alternative_days' => $data['alternative_days'] ?? null,
                'observations' => $data['observations'] ?? null,
                'is_open_for_players' => (bool) ($data['is_open_for_players'] ?? false),
                'open_slots_limit' => ! empty($data['is_open_for_players']) ? ($data['open_slots_limit'] ?? null) : null,
                'status' => 'proposed',
            ]);

            $this->logStatus($match, null, 'proposed', $actor->id, [
                'field_name' => $fieldName,
                'scheduled_at' => $scheduledAt->toIso8601String(),
            ]);

            $this->notificationService->notifyTeamManagers(
                team: $invitedTeam,
                type: 'match_invitation_received',
                title: 'Novo convite de partida',
                body: "{$invitingTeam->name} convidou o {$invitedTeam->name} para {$scheduledAt->format('d/m/Y • H\\hi')}.",
                data: [
                    'entity_type' => 'match',
                    'entity_id' => (string) $match->id,
                    'route' => "/matches/{$match->id}",
                ],
            );

            return $match->load(['invitingTeam', 'invitedTeam', 'field', 'result', 'statusLogs']);
        });
    }

    public function acceptMatch(User $actor, GameMatch $match): GameMatch
    {
        if ($match->status !== 'proposed') {
            throw new UnprocessableEntityHttpException('Apenas confrontos no estado Proposto podem ser aceites.');
        }

        return DB::transaction(function () use ($actor, $match): GameMatch {
            $match->forceFill([
                'status' => 'confirmed',
                'confirmed_at' => now(),
            ])->save();

            $this->logStatus($match, 'proposed', 'confirmed', $actor->id);

            $this->notificationService->notifyTeamManagers(
                team: $match->invitingTeam,
                type: 'match_invitation_accepted',
                title: 'Partida confirmada!',
                body: "{$match->invitedTeam->name} aceitou o confronto em {$match->field_name}.",
                data: [
                    'entity_type' => 'match',
                    'entity_id' => (string) $match->id,
                    'route' => "/matches/{$match->id}",
                ],
            );

            return $match->fresh(['invitingTeam', 'invitedTeam', 'field', 'result', 'statusLogs']);
        });
    }

    public function rejectMatch(User $actor, GameMatch $match, ?string $reason = null): GameMatch
    {
        if ($match->status !== 'proposed') {
            throw new UnprocessableEntityHttpException('Apenas confrontos no estado Proposto podem ser recusados.');
        }

        return DB::transaction(function () use ($actor, $match, $reason): GameMatch {
            $match->forceFill([
                'status' => 'cancelled',
                'cancellation_reason' => $reason ?: 'Convite recusado pela equipa convidada.',
                'cancelled_by_user_id' => $actor->id,
                'cancelled_at' => now(),
            ])->save();

            $this->logStatus($match, 'proposed', 'cancelled', $actor->id, ['reason' => $match->cancellation_reason]);

            $this->notificationService->notifyTeamManagers(
                team: $match->invitingTeam,
                type: 'match_invitation_rejected',
                title: 'Convite de partida recusado',
                body: "{$match->invitedTeam->name} recusou o convite de partida.",
                data: [
                    'entity_type' => 'match',
                    'entity_id' => (string) $match->id,
                    'route' => "/matches/{$match->id}",
                ],
            );

            return $match->fresh(['invitingTeam', 'invitedTeam', 'field', 'result', 'statusLogs']);
        });
    }

    public function cancelMatch(User $actor, GameMatch $match, ?string $reason = null): GameMatch
    {
        if (! in_array($match->status, ['proposed', 'confirmed'], true)) {
            throw new UnprocessableEntityHttpException('Este confronto já não pode ser cancelado.');
        }

        $previousStatus = $match->status;

        return DB::transaction(function () use ($actor, $match, $previousStatus, $reason): GameMatch {
            $match->forceFill([
                'status' => 'cancelled',
                'cancellation_reason' => $reason ?: 'Cancelado por um gestor da equipa.',
                'cancelled_by_user_id' => $actor->id,
                'cancelled_at' => now(),
            ])->save();

            $this->logStatus($match, $previousStatus, 'cancelled', $actor->id, ['reason' => $match->cancellation_reason]);

            $otherTeam = $actor->isManagerOf($match->inviting_team_id)
                ? $match->invitedTeam
                : $match->invitingTeam;

            $this->notificationService->notifyTeamManagers(
                team: $otherTeam,
                type: 'match_invitation_rejected',
                title: 'Partida cancelada',
                body: "O confronto {$match->invitingTeam->name} vs {$match->invitedTeam->name} foi cancelado.",
                data: [
                    'entity_type' => 'match',
                    'entity_id' => (string) $match->id,
                    'route' => "/matches/{$match->id}",
                ],
            );

            return $match->fresh(['invitingTeam', 'invitedTeam', 'field', 'result', 'statusLogs']);
        });
    }

    /**
     * @param  array<string, mixed>  $data
     */
    public function submitResult(User $actor, GameMatch $match, array $data): GameMatch
    {
        if ($match->status !== 'confirmed') {
            throw new UnprocessableEntityHttpException('Só é possível registar resultado em partidas confirmadas.');
        }

        if ($match->result && $match->result->status === 'confirmed') {
            throw new UnprocessableEntityHttpException('O resultado deste confronto já foi confirmado.');
        }

        $submittingTeamId = $actor->isManagerOf($match->inviting_team_id)
            ? $match->inviting_team_id
            : $match->invited_team_id;

        $opposingTeam = $submittingTeamId === $match->inviting_team_id
            ? $match->invitedTeam
            : $match->invitingTeam;

        return DB::transaction(function () use ($actor, $match, $data, $submittingTeamId, $opposingTeam): GameMatch {
            MatchResult::query()->updateOrCreate(
                ['match_id' => $match->id],
                [
                    'inviting_team_score' => (int) $data['inviting_team_score'],
                    'invited_team_score' => (int) $data['invited_team_score'],
                    'submitted_by_team_id' => $submittingTeamId,
                    'submitted_by_user_id' => $actor->id,
                    'status' => 'submitted',
                    'confirmed_by_user_id' => null,
                    'confirmed_at' => null,
                    'contested_by_user_id' => null,
                    'contested_reason' => null,
                    'contested_at' => null,
                ]
            );

            if ($match->is_open_for_players) {
                $match->forceFill(['is_open_for_players' => false])->save();
            }

            if (array_key_exists('goals', $data) && is_array($data['goals'])) {
                $match->goals()->delete();
                foreach ($data['goals'] as $goal) {
                    MatchGoal::query()->create([
                        'match_id' => $match->id,
                        'team_id' => (int) $goal['team_id'],
                        'player_user_id' => (int) $goal['player_user_id'],
                        'goals_count' => (int) $goal['goals_count'],
                    ]);
                }
            }

            $scoreText = "{$data['inviting_team_score']} – {$data['invited_team_score']}";

            $this->logStatus($match, $match->status, 'result_submitted', $actor->id, [
                'score' => $scoreText,
                'submitted_by_team_id' => $submittingTeamId,
            ]);

            $this->notificationService->notifyTeamManagers(
                team: $opposingTeam,
                type: 'match_result_submitted',
                title: 'Resultado submetido — confirma o placar',
                body: "Foi registado o resultado {$scoreText} no jogo {$match->invitingTeam->name} vs {$match->invitedTeam->name}.",
                data: [
                    'entity_type' => 'match',
                    'entity_id' => (string) $match->id,
                    'route' => "/matches/{$match->id}",
                ],
            );

            return $match->fresh(['invitingTeam', 'invitedTeam', 'field', 'result', 'goals.player.playerProfile', 'statusLogs']);
        });
    }

    public function confirmResult(User $actor, GameMatch $match): GameMatch
    {
        $result = $match->result;
        if (! $result || $result->status !== 'submitted') {
            throw new UnprocessableEntityHttpException('Não existe um resultado submetido à espera de confirmação.');
        }

        if ($actor->isManagerOf($result->submitted_by_team_id) && ! $this->isManagerOfOpposingTeam($actor, $match, $result->submitted_by_team_id)) {
            throw new UnprocessableEntityHttpException('Apenas a equipa adversária pode confirmar o resultado submetido.');
        }

        return DB::transaction(function () use ($actor, $match, $result): GameMatch {
            $result->forceFill([
                'status' => 'confirmed',
                'confirmed_by_user_id' => $actor->id,
                'confirmed_at' => now(),
                'stats_applied_at' => now(),
            ])->save();

            $match->forceFill([
                'status' => 'realized',
                'realized_at' => now(),
                'is_open_for_players' => false,
            ])->save();

            $this->logStatus($match, 'confirmed', 'realized', $actor->id, [
                'score' => "{$result->inviting_team_score} – {$result->invited_team_score}",
            ]);

            $this->statisticsService->refreshForFinalizedMatch($match);

            $scoreText = "{$result->inviting_team_score} – {$result->invited_team_score}";
            foreach ([$match->invitingTeam, $match->invitedTeam] as $team) {
                $this->notificationService->notifyTeamMembers(
                    team: $team,
                    type: 'match_result_confirmed',
                    title: 'Resultado oficial confirmado',
                    body: "{$match->invitingTeam->name} {$scoreText} {$match->invitedTeam->name} foi confirmado.",
                    data: [
                        'entity_type' => 'match',
                        'entity_id' => (string) $match->id,
                        'route' => "/matches/{$match->id}",
                    ],
                );
            }

            return $match->fresh(['invitingTeam', 'invitedTeam', 'field', 'result', 'goals.player.playerProfile', 'statusLogs']);
        });
    }

    public function contestResult(User $actor, GameMatch $match, string $reason): GameMatch
    {
        $result = $match->result;
        if (! $result || $result->status !== 'submitted') {
            throw new UnprocessableEntityHttpException('Não existe um resultado submetido para contestar.');
        }

        return DB::transaction(function () use ($actor, $match, $result, $reason): GameMatch {
            $result->forceFill([
                'status' => 'contested',
                'contested_by_user_id' => $actor->id,
                'contested_reason' => $reason,
                'contested_at' => now(),
            ])->save();

            $this->logStatus($match, $match->status, 'result_contested', $actor->id, [
                'reason' => $reason,
            ]);

            $this->notificationService->notifyTeamManagers(
                team: $result->submitted_by_team_id,
                type: 'match_result_contested',
                title: 'Resultado contestado',
                body: "O resultado de {$match->invitingTeam->name} vs {$match->invitedTeam->name} foi contestado.",
                data: [
                    'entity_type' => 'match',
                    'entity_id' => (string) $match->id,
                    'route' => "/matches/{$match->id}",
                ],
            );

            return $match->fresh(['invitingTeam', 'invitedTeam', 'field', 'result', 'goals.player.playerProfile', 'openParticipants.user.playerProfile', 'statusLogs']);
        });
    }

    public function joinOpenMatch(User $actor, GameMatch $match): GameMatch
    {
        if (! $match->is_open_for_players) {
            throw new UnprocessableEntityHttpException('Esta partida não está aberta para jogadores externos.');
        }

        if (! in_array($match->status, ['proposed', 'confirmed'], true) || $match->result !== null) {
            throw new UnprocessableEntityHttpException('Já não é possível juntar-se a esta partida.');
        }

        if ($match->openParticipants()->where('user_id', $actor->id)->exists()) {
            throw new UnprocessableEntityHttpException('Já estás inscrito nesta partida.');
        }

        if ($match->open_slots_limit !== null && $match->openParticipants()->count() >= $match->open_slots_limit) {
            throw new UnprocessableEntityHttpException('As vagas abertas para esta partida já estão preenchidas.');
        }

        return DB::transaction(function () use ($actor, $match): GameMatch {
            MatchOpenParticipant::query()->create([
                'match_id' => $match->id,
                'user_id' => $actor->id,
                'joined_at' => now(),
            ]);

            $playerName = $actor->playerProfile?->full_name ?? $actor->name ?? 'Um jogador';
            $this->notificationService->notifyTeamManagers(
                team: $match->invitingTeam,
                type: 'match_open_player_joined',
                title: 'Novo jogador na partida aberta',
                body: "{$playerName} juntou-se à partida {$match->invitingTeam->name} vs {$match->invitedTeam->name}.",
                data: [
                    'entity_type' => 'match',
                    'entity_id' => (string) $match->id,
                    'route' => "/matches/{$match->id}",
                ],
            );

            return $match->fresh(['invitingTeam', 'invitedTeam', 'field', 'result', 'goals.player.playerProfile', 'openParticipants.user.playerProfile', 'statusLogs']);
        });
    }

    public function leaveOpenMatch(User $actor, GameMatch $match): GameMatch
    {
        $match->openParticipants()->where('user_id', $actor->id)->delete();

        return $match->fresh(['invitingTeam', 'invitedTeam', 'field', 'result', 'goals.player.playerProfile', 'openParticipants.user.playerProfile', 'attendances.user.playerProfile', 'statusLogs']);
    }

    public function respondAttendance(User $actor, GameMatch $match, string $status): GameMatch
    {
        if ($match->status !== 'confirmed') {
            throw new UnprocessableEntityHttpException('A confirmação de presença está disponível apenas em partidas confirmadas.');
        }

        $teamId = null;
        if ($actor->isActiveMemberOf($match->inviting_team_id)) {
            $teamId = $match->inviting_team_id;
        } elseif ($actor->isActiveMemberOf($match->invited_team_id)) {
            $teamId = $match->invited_team_id;
        }

        if ($teamId === null) {
            throw new AccessDeniedHttpException('Apenas membros das equipas participantes podem confirmar presença.');
        }

        MatchAttendance::query()->updateOrCreate(
            [
                'match_id' => $match->id,
                'user_id' => $actor->id,
            ],
            [
                'team_id' => $teamId,
                'status' => $status,
                'responded_at' => now(),
            ]
        );

        return $match->fresh(['invitingTeam', 'invitedTeam', 'field', 'result', 'goals.player.playerProfile', 'openParticipants.user.playerProfile', 'attendances.user.playerProfile', 'statusLogs']);
    }

    public function updateOpenSlots(User $actor, GameMatch $match, bool $isOpen, ?int $limit = null): GameMatch
    {
        if (! $actor->isManagerOf($match->inviting_team_id) && ! $actor->isManagerOf($match->invited_team_id)) {
            throw new AccessDeniedHttpException('Apenas administradores das equipas podem gerir as vagas abertas.');
        }

        if (! in_array($match->status, ['proposed', 'confirmed'], true) || $match->result !== null) {
            throw new UnprocessableEntityHttpException('Não é possível abrir vagas depois do confronto ter resultado registado ou concluído.');
        }

        $match->forceFill([
            'is_open_for_players' => $isOpen,
            'open_slots_limit' => $isOpen ? $limit : null,
        ])->save();

        return $match->fresh(['invitingTeam', 'invitedTeam', 'field', 'result', 'goals.player.playerProfile', 'openParticipants.user.playerProfile', 'attendances.user.playerProfile', 'teamRatings.rater.playerProfile', 'teamRatings.ratedTeam', 'statusLogs']);
    }

    public function rateOpponentTeam(User $actor, GameMatch $match, int $rating, ?string $comment = null): GameMatch
    {
        if ($match->status !== 'realized') {
            throw new UnprocessableEntityHttpException('Só é possível avaliar equipas depois do confronto realizado e concluído.');
        }

        $isHostMember = $actor->isActiveMemberOf($match->inviting_team_id);
        $isGuestMember = $actor->isActiveMemberOf($match->invited_team_id);

        if (! $isHostMember && ! $isGuestMember) {
            throw new AccessDeniedHttpException('Apenas membros das equipas participantes podem avaliar a equipa adversária.');
        }

        $raterTeamId = $isHostMember ? $match->inviting_team_id : $match->invited_team_id;
        $ratedTeamId = $isHostMember ? $match->invited_team_id : $match->inviting_team_id;

        MatchTeamRating::query()->updateOrCreate(
            [
                'match_id' => $match->id,
                'rater_user_id' => $actor->id,
                'rated_team_id' => $ratedTeamId,
            ],
            [
                'rater_team_id' => $raterTeamId,
                'rating' => $rating,
                'comment' => $comment !== null && trim($comment) !== '' ? trim($comment) : null,
            ]
        );

        return $match->fresh(['invitingTeam', 'invitedTeam', 'field', 'result', 'goals.player.playerProfile', 'openParticipants.user.playerProfile', 'attendances.user.playerProfile', 'teamRatings.rater.playerProfile', 'teamRatings.ratedTeam', 'statusLogs']);
    }

    /**
     * @return array<string, bool>
     */
    public function allowedActionsFor(User $user, GameMatch $match): array
    {
        $isHostManager = $user->isManagerOf($match->inviting_team_id);
        $isGuestManager = $user->isManagerOf($match->invited_team_id);
        $isAnyManager = $isHostManager || $isGuestManager;

        $result = $match->result;
        $canConfirmOrContest = false;

        if ($match->status === 'confirmed' && $result && $result->status === 'submitted') {
            $canConfirmOrContest = $this->isManagerOfOpposingTeam($user, $match, $result->submitted_by_team_id);
        }

        $isMatchActiveForJoin = in_array($match->status, ['proposed', 'confirmed'], true);
        $isJoinedOpen = $match->relationLoaded('openParticipants')
            ? $match->openParticipants->contains('user_id', $user->id)
            : $match->openParticipants()->where('user_id', $user->id)->exists();
        $openCount = $match->relationLoaded('openParticipants')
            ? $match->openParticipants->count()
            : $match->openParticipants()->count();
        $hasSlotAvailable = $match->open_slots_limit === null || $openCount < $match->open_slots_limit;
        $isTeamMember = $user->isActiveMemberOf($match->inviting_team_id) || $user->isActiveMemberOf($match->invited_team_id);

        return [
            'can_accept' => $match->status === 'proposed' && $isGuestManager,
            'can_reject' => $match->status === 'proposed' && $isGuestManager,
            'can_cancel' => $isMatchActiveForJoin && $isAnyManager && (! $result || $result->status !== 'confirmed'),
            'can_submit_result' => $match->status === 'confirmed' && $isAnyManager && (! $result || $result->status === 'contested'),
            'can_confirm_result' => $canConfirmOrContest,
            'can_contest_result' => $canConfirmOrContest,
            'can_join_open_match' => $match->is_open_for_players && $isMatchActiveForJoin && ! $result && ! $isJoinedOpen && ! $isTeamMember && $hasSlotAvailable,
            'can_leave_open_match' => $isJoinedOpen && $isMatchActiveForJoin && ! $result,
            'can_rsvp' => $match->status === 'confirmed' && ! $result && $isTeamMember,
            'can_toggle_open_slots' => $isMatchActiveForJoin && ! $result && $isAnyManager,
            'can_rate_opponent' => $match->status === 'realized' && $isTeamMember,
        ];
    }

    private function isManagerOfOpposingTeam(User $user, GameMatch $match, int $submittedByTeamId): bool
    {
        $opposingTeamId = $submittedByTeamId === $match->inviting_team_id
            ? $match->invited_team_id
            : $match->inviting_team_id;

        return $user->isManagerOf($opposingTeamId);
    }

    /**
     * @param  array<string, mixed>|null  $metadata
     */
    private function logStatus(GameMatch $match, ?string $from, string $to, ?int $actorUserId, ?array $metadata = null): void
    {
        MatchStatusLog::query()->create([
            'match_id' => $match->id,
            'from_status' => $from,
            'to_status' => $to,
            'actor_user_id' => $actorUserId,
            'metadata' => $metadata,
            'created_at' => now(),
        ]);
    }
}

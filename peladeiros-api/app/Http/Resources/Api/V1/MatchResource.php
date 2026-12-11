<?php

namespace App\Http\Resources\Api\V1;

use App\Models\GameMatch;
use App\Services\MatchService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin GameMatch */
class MatchResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $user = $request->user();
        $allowedActions = $user
            ? app(MatchService::class)->allowedActionsFor($user, $this->resource)
            : null;

        $openParticipantsCount = $this->relationLoaded('openParticipants')
            ? $this->openParticipants->count()
            : (isset($this->open_participants_count) ? (int) $this->open_participants_count : $this->openParticipants()->count());

        $isViewerJoined = false;
        $viewerAttendance = null;
        if ($user) {
            $isViewerJoined = $this->relationLoaded('openParticipants')
                ? $this->openParticipants->contains('user_id', $user->id)
                : $this->openParticipants()->where('user_id', $user->id)->exists();

            $viewerAttendance = $this->relationLoaded('attendances')
                ? $this->attendances->firstWhere('user_id', $user->id)?->status
                : $this->attendances()->where('user_id', $user->id)->value('status');
        }

        $goingCount = $this->relationLoaded('attendances')
            ? $this->attendances->where('status', 'going')->count()
            : $this->attendances()->where('status', 'going')->count();
        $notGoingCount = $this->relationLoaded('attendances')
            ? $this->attendances->where('status', 'not_going')->count()
            : $this->attendances()->where('status', 'not_going')->count();

        $attentionLabel = null;
        if ($this->status === 'confirmed') {
            $resultStatus = $this->relationLoaded('result')
                ? $this->result?->status
                : $this->result()->value('status');

            if ($resultStatus === 'submitted') {
                $attentionLabel = 'Aguarda confirmação do resultado';
            } elseif ($resultStatus === 'contested') {
                $attentionLabel = 'Resultado contestado — rever';
            } elseif ($resultStatus === null && $this->scheduled_at !== null && $this->scheduled_at->isPast()) {
                $attentionLabel = 'Aguarda registo de resultado';
            }
        }

        $viewerRating = null;
        if ($user) {
            $vr = $this->relationLoaded('teamRatings')
                ? $this->teamRatings->firstWhere('rater_user_id', $user->id)
                : $this->teamRatings()->where('rater_user_id', $user->id)->first();
            if ($vr) {
                $viewerRating = [
                    'rated_team_id' => $vr->rated_team_id,
                    'rating' => $vr->rating,
                    'comment' => $vr->comment,
                ];
            }
        }

        $baseUrl = rtrim($request->getSchemeAndHttpHost() ?: config('app.url'), '/');

        return [
            'id' => $this->id,
            'status' => $this->status,
            'match_date' => $this->match_date?->format('Y-m-d'),
            'match_time' => substr((string) $this->match_time, 0, 5),
            'scheduled_at' => $this->scheduled_at?->toIso8601String(),
            'field_id' => $this->field_id,
            'field_name' => $this->field_name,
            'alternative_days' => $this->alternative_days ?? [],
            'observations' => $this->observations,
            'is_open_for_players' => (bool) $this->is_open_for_players,
            'open_slots_limit' => $this->open_slots_limit,
            'open_participants_count' => $openParticipantsCount,
            'is_viewer_joined' => $isViewerJoined,
            'viewer_attendance' => $viewerAttendance,
            'attendance_summary' => [
                'going_count' => $goingCount,
                'not_going_count' => $notGoingCount,
            ],
            'needs_result_attention' => $attentionLabel !== null,
            'attention_label' => $attentionLabel,
            'viewer_rating' => $viewerRating,
            'cancellation_reason' => $this->cancellation_reason,
            'inviting_team' => $this->whenLoaded('invitingTeam', fn () => new TeamResource($this->invitingTeam)),
            'invited_team' => $this->whenLoaded('invitedTeam', fn () => new TeamResource($this->invitedTeam)),
            'open_participants' => $this->whenLoaded('openParticipants', fn () => $this->openParticipants->map(fn ($p) => [
                'user_id' => $p->user_id,
                'full_name' => $p->user?->playerProfile?->full_name ?? $p->user?->name ?? 'Jogador',
                'position' => $p->user?->playerProfile?->position,
                'photo_url' => $p->user?->playerProfile?->photo_path
                    ? $baseUrl.'/storage/'.ltrim($p->user->playerProfile->photo_path, '/')
                    : null,
                'joined_at' => $p->joined_at?->toIso8601String(),
            ])),
            'attendances' => $this->whenLoaded('attendances', fn () => $this->attendances->map(fn ($a) => [
                'user_id' => $a->user_id,
                'team_id' => $a->team_id,
                'status' => $a->status,
                'full_name' => $a->user?->playerProfile?->full_name ?? $a->user?->name ?? 'Jogador',
                'position' => $a->user?->playerProfile?->position,
                'photo_url' => $a->user?->playerProfile?->photo_path
                    ? $baseUrl.'/storage/'.ltrim($a->user->playerProfile->photo_path, '/')
                    : null,
                'responded_at' => $a->responded_at?->toIso8601String(),
            ])),
            'team_ratings' => $this->whenLoaded('teamRatings', fn () => $this->teamRatings->map(fn ($r) => [
                'id' => $r->id,
                'rater_user_id' => $r->rater_user_id,
                'rater_name' => $r->rater?->playerProfile?->full_name ?? $r->rater?->name ?? 'Jogador',
                'rated_team_id' => $r->rated_team_id,
                'rated_team_name' => $r->ratedTeam?->name,
                'rating' => $r->rating,
                'comment' => $r->comment,
                'created_at' => $r->created_at?->toIso8601String(),
            ])),
            'result' => $this->whenLoaded('result', fn () => $this->result ? [
                'inviting_team_score' => $this->result->inviting_team_score,
                'invited_team_score' => $this->result->invited_team_score,
                'submitted_by_team_id' => $this->result->submitted_by_team_id,
                'status' => $this->result->status,
                'confirmed_at' => $this->result->confirmed_at?->toIso8601String(),
                'contested_reason' => $this->result->contested_reason,
                'contested_at' => $this->result->contested_at?->toIso8601String(),
            ] : null),
            'goals' => $this->whenLoaded('goals', fn () => $this->goals->map(fn ($g) => [
                'team_id' => $g->team_id,
                'player_user_id' => $g->player_user_id,
                'player_name' => $g->player?->playerProfile?->full_name,
                'goals_count' => $g->goals_count,
            ])),
            'status_logs' => $this->whenLoaded('statusLogs', fn () => $this->statusLogs->map(fn ($log) => [
                'from_status' => $log->from_status,
                'to_status' => $log->to_status,
                'metadata' => $log->metadata,
                'created_at' => $log->created_at?->toIso8601String(),
            ])),
            'allowed_actions' => $allowedActions,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}

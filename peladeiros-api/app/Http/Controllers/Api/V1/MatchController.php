<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Match\StoreMatchRequest;
use App\Http\Requests\Api\V1\Match\SubmitMatchResultRequest;
use App\Http\Resources\Api\V1\MatchResource;
use App\Models\GameMatch;
use App\Services\MatchService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class MatchController extends Controller
{
    public function __construct(
        private readonly MatchService $matchService,
    ) {}

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $userTeamIds = $user->activeMemberships()->pluck('team_id')->all();

        if (empty($userTeamIds)) {
            return response()->json([
                'data' => [],
                'meta' => ['current_page' => 1, 'per_page' => 20, 'total' => 0, 'last_page' => 1],
            ]);
        }

        if ($request->filled('team_id')) {
            $requestedTeamId = $request->integer('team_id');
            $userTeamIds = in_array($requestedTeamId, $userTeamIds, true) ? [$requestedTeamId] : [];
        }

        $filter = (string) $request->string('filter', 'all');

        $query = GameMatch::query()
            ->with(['invitingTeam', 'invitedTeam', 'result'])
            ->withCount('openParticipants');

        if ($filter === 'sent') {
            $query->whereIn('inviting_team_id', $userTeamIds);
        } elseif ($filter === 'received') {
            $query->whereIn('invited_team_id', $userTeamIds);
        } else {
            $query->where(function ($q) use ($userTeamIds) {
                $q->whereIn('inviting_team_id', $userTeamIds)
                    ->orWhereIn('invited_team_id', $userTeamIds);
            });
        }

        if ($request->filled('status')) {
            $query->where('status', (string) $request->string('status'));
        }

        $matches = $query->orderByDesc('scheduled_at')->paginate(20);

        return MatchResource::collection($matches)->response();
    }

    public function store(StoreMatchRequest $request): JsonResponse
    {
        $invitingTeamId = $request->integer('inviting_team_id');
        if (! $request->user()->isManagerOf($invitingTeamId)) {
            return response()->json([
                'message' => 'Apenas administradores autorizados da equipa podem marcar partidas.',
                'error_code' => 'FORBIDDEN',
            ], 403);
        }

        $match = $this->matchService->createMatch($request->user(), $request->validated());

        return response()->json([
            'data' => new MatchResource($match),
            'message' => 'Convite de partida enviado com sucesso.',
        ], 201);
    }

    public function show(Request $request, GameMatch $match): JsonResponse
    {
        $user = $request->user();
        $isMember = $user->isActiveMemberOf($match->inviting_team_id)
            || $user->isActiveMemberOf($match->invited_team_id);
        $isOpenParticipant = $match->openParticipants()->where('user_id', $user->id)->exists();

        if (! $isMember && ! $isOpenParticipant && ! $match->is_open_for_players && $match->status !== 'realized') {
            return response()->json([
                'message' => 'Não tens permissão para ver este confronto.',
                'error_code' => 'FORBIDDEN',
            ], 403);
        }

        $match->load([
            'invitingTeam.province',
            'invitingTeam.municipality',
            'invitedTeam.province',
            'invitedTeam.municipality',
            'field',
            'result',
            'goals.player.playerProfile',
            'openParticipants.user.playerProfile',
            'attendances.user.playerProfile',
            'teamRatings.rater.playerProfile',
            'teamRatings.ratedTeam',
            'statusLogs',
        ]);

        return response()->json([
            'data' => new MatchResource($match),
        ]);
    }

    public function joinOpen(Request $request, GameMatch $match): JsonResponse
    {
        $updated = $this->matchService->joinOpenMatch($request->user(), $match);

        return response()->json([
            'data' => new MatchResource($updated),
            'message' => 'Juntaste-te à partida com sucesso!',
        ]);
    }

    public function leaveOpen(Request $request, GameMatch $match): JsonResponse
    {
        $updated = $this->matchService->leaveOpenMatch($request->user(), $match);

        return response()->json([
            'data' => new MatchResource($updated),
            'message' => 'Saíste da lista de jogadores desta partida.',
        ]);
    }

    public function respondAttendance(Request $request, GameMatch $match): JsonResponse
    {
        $validated = $request->validate([
            'status' => ['required', 'in:going,not_going'],
        ]);

        $updated = $this->matchService->respondAttendance($request->user(), $match, $validated['status']);

        return response()->json([
            'data' => new MatchResource($updated),
            'message' => $validated['status'] === 'going'
                ? 'Presença confirmada!'
                : 'Ausência registada.',
        ]);
    }

    public function updateOpenSlots(Request $request, GameMatch $match): JsonResponse
    {
        $validated = $request->validate([
            'is_open_for_players' => ['required', 'boolean'],
            'open_slots_limit' => ['nullable', 'integer', 'min:1', 'max:50'],
        ]);

        $updated = $this->matchService->updateOpenSlots(
            $request->user(),
            $match,
            (bool) $validated['is_open_for_players'],
            $validated['open_slots_limit'] ?? null,
        );

        return response()->json([
            'data' => new MatchResource($updated),
            'message' => $validated['is_open_for_players']
                ? 'Vagas abertas activadas para esta partida.'
                : 'Vagas abertas encerradas.',
        ]);
    }

    public function rateTeam(Request $request, GameMatch $match): JsonResponse
    {
        $validated = $request->validate([
            'rating' => ['required', 'integer', 'min:1', 'max:5'],
            'comment' => ['nullable', 'string', 'max:400'],
        ]);

        $updated = $this->matchService->rateOpponentTeam(
            $request->user(),
            $match,
            (int) $validated['rating'],
            $validated['comment'] ?? null,
        );

        return response()->json([
            'data' => new MatchResource($updated),
            'message' => 'Avaliação registada com sucesso!',
        ]);
    }

    public function accept(Request $request, GameMatch $match): JsonResponse
    {
        Gate::authorize('accept', $match);

        $updated = $this->matchService->acceptMatch($request->user(), $match);

        return response()->json([
            'data' => new MatchResource($updated),
            'message' => 'Convite de partida aceite.',
        ]);
    }

    public function reject(Request $request, GameMatch $match): JsonResponse
    {
        Gate::authorize('reject', $match);

        $validated = $request->validate([
            'reason' => ['nullable', 'string', 'max:300'],
        ]);

        $updated = $this->matchService->rejectMatch($request->user(), $match, $validated['reason'] ?? null);

        return response()->json([
            'data' => new MatchResource($updated),
            'message' => 'Convite de partida recusado.',
        ]);
    }

    public function cancel(Request $request, GameMatch $match): JsonResponse
    {
        Gate::authorize('cancel', $match);

        $validated = $request->validate([
            'reason' => ['nullable', 'string', 'max:300'],
        ]);

        $updated = $this->matchService->cancelMatch($request->user(), $match, $validated['reason'] ?? null);

        return response()->json([
            'data' => new MatchResource($updated),
            'message' => 'Partida cancelada com sucesso.',
        ]);
    }

    public function submitResult(SubmitMatchResultRequest $request, GameMatch $match): JsonResponse
    {
        Gate::authorize('submitResult', $match);

        $updated = $this->matchService->submitResult($request->user(), $match, $request->validated());

        return response()->json([
            'data' => new MatchResource($updated),
            'message' => 'Resultado submetido. Aguarda confirmação da equipa adversária.',
        ]);
    }

    public function confirmResult(Request $request, GameMatch $match): JsonResponse
    {
        Gate::authorize('reviewResult', $match);

        $updated = $this->matchService->confirmResult($request->user(), $match);

        return response()->json([
            'data' => new MatchResource($updated),
            'message' => 'Resultado confirmado e estatísticas actualizadas.',
        ]);
    }

    public function contestResult(Request $request, GameMatch $match): JsonResponse
    {
        Gate::authorize('reviewResult', $match);

        $validated = $request->validate([
            'reason' => ['required', 'string', 'min:5', 'max:400'],
        ]);

        $updated = $this->matchService->contestResult($request->user(), $match, $validated['reason']);

        return response()->json([
            'data' => new MatchResource($updated),
            'message' => 'Resultado contestado. A equipa adversária foi notificada.',
        ]);
    }
}

<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\MembershipRequestResource;
use App\Models\Team;
use App\Models\TeamMembershipRequest;
use App\Models\User;
use App\Services\MembershipService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class MembershipRequestController extends Controller
{
    public function __construct(
        private readonly MembershipService $membershipService,
    ) {}

    public function requestToJoin(Request $request, Team $team): JsonResponse
    {
        $validated = $request->validate([
            'message' => ['nullable', 'string', 'max:300'],
        ]);

        $membershipRequest = $this->membershipService->requestToJoinTeam(
            player: $request->user(),
            team: $team,
            message: $validated['message'] ?? null,
        );

        return response()->json([
            'data' => new MembershipRequestResource($membershipRequest),
            'message' => 'Solicitação enviada com sucesso.',
        ], 201);
    }

    public function invitePlayer(Request $request, Team $team): JsonResponse
    {
        Gate::authorize('invitePlayer', $team);

        $validated = $request->validate([
            'player_user_id' => ['required', 'integer', 'exists:users,id'],
            'message' => ['nullable', 'string', 'max:300'],
        ]);

        $player = User::query()->findOrFail($validated['player_user_id']);

        $invitation = $this->membershipService->invitePlayerToTeam(
            manager: $request->user(),
            team: $team,
            player: $player,
            message: $validated['message'] ?? null,
        );

        return response()->json([
            'data' => new MembershipRequestResource($invitation),
            'message' => 'Convite enviado ao jogador com sucesso.',
        ], 201);
    }

    public function myRequests(Request $request): JsonResponse
    {
        $query = TeamMembershipRequest::query()
            ->with(['team.province', 'team.municipality', 'team.favoriteField'])
            ->where('player_user_id', $request->user()->id);

        if ($request->filled('direction')) {
            $query->where('direction', (string) $request->string('direction'));
        }
        if ($request->filled('status')) {
            $query->where('status', (string) $request->string('status'));
        }

        $items = $query->orderByDesc('created_at')->paginate(20);

        return MembershipRequestResource::collection($items)->response();
    }

    public function teamRequests(Request $request, Team $team): JsonResponse
    {
        Gate::authorize('manageRoster', $team);

        $query = TeamMembershipRequest::query()
            ->with(['player.playerProfile.province', 'player.playerProfile.municipality', 'team'])
            ->where('team_id', $team->id);

        if ($request->filled('direction')) {
            $query->where('direction', (string) $request->string('direction'));
        }
        if ($request->filled('status')) {
            $query->where('status', (string) $request->string('status'));
        }

        $items = $query->orderByDesc('created_at')->paginate(20);

        return MembershipRequestResource::collection($items)->response();
    }

    public function accept(Request $request, TeamMembershipRequest $membershipRequest): JsonResponse
    {
        Gate::authorize('respond', $membershipRequest);

        $updated = $this->membershipService->acceptRequest($request->user(), $membershipRequest);

        return response()->json([
            'data' => new MembershipRequestResource($updated),
            'message' => 'Adesão aceite com sucesso.',
        ]);
    }

    public function reject(Request $request, TeamMembershipRequest $membershipRequest): JsonResponse
    {
        Gate::authorize('respond', $membershipRequest);

        $updated = $this->membershipService->rejectRequest($request->user(), $membershipRequest);

        return response()->json([
            'data' => new MembershipRequestResource($updated),
            'message' => 'Pedido recusado com sucesso.',
        ]);
    }

    public function cancel(Request $request, TeamMembershipRequest $membershipRequest): JsonResponse
    {
        Gate::authorize('cancel', $membershipRequest);

        $updated = $this->membershipService->cancelRequest($request->user(), $membershipRequest);

        return response()->json([
            'data' => new MembershipRequestResource($updated),
            'message' => 'Pedido cancelado com sucesso.',
        ]);
    }
}

<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\DeletionRequest;
use App\Models\Team;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DeletionRequestController extends Controller
{
    public function mine(Request $request): JsonResponse
    {
        $items = DeletionRequest::query()
            ->with('team:id,name')
            ->where('requester_user_id', $request->user()->id)
            ->orderByDesc('created_at')
            ->limit(20)
            ->get()
            ->map(fn (DeletionRequest $r) => [
                'id' => $r->id,
                'target_type' => $r->target_type,
                'team_id' => $r->team_id,
                'team_name' => $r->team?->name,
                'reason' => $r->reason,
                'status' => $r->status,
                'admin_notes' => $r->admin_notes,
                'due_at' => $r->due_at?->toIso8601String(),
                'created_at' => $r->created_at?->toIso8601String(),
            ]);

        return response()->json(['data' => $items]);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'target_type' => ['required', 'in:account,team'],
            'team_id' => ['nullable', 'required_if:target_type,team', 'integer', 'exists:teams,id'],
            'reason' => ['nullable', 'string', 'max:500'],
        ]);

        $user = $request->user();
        $targetType = (string) $validated['target_type'];
        $teamId = $targetType === 'team' ? (int) $validated['team_id'] : null;

        if ($targetType === 'team') {
            $team = Team::query()->findOrFail($teamId);
            if (! $user->isManagerOf($team->id)) {
                return response()->json([
                    'message' => 'Apenas administradores da equipa podem solicitar a sua eliminação.',
                    'error_code' => 'FORBIDDEN',
                ], 403);
            }
        }

        $exists = DeletionRequest::query()
            ->where('requester_user_id', $user->id)
            ->where('target_type', $targetType)
            ->when($teamId !== null, fn ($q) => $q->where('team_id', $teamId))
            ->where('status', 'pending')
            ->exists();

        if ($exists) {
            return response()->json([
                'message' => 'Já tens um pedido de eliminação pendente. A administração irá responder dentro de 48 horas.',
                'error_code' => 'DELETION_REQUEST_ALREADY_PENDING',
            ], 422);
        }

        $req = DeletionRequest::query()->create([
            'target_type' => $targetType,
            'requester_user_id' => $user->id,
            'team_id' => $teamId,
            'reason' => isset($validated['reason']) && trim($validated['reason']) !== ''
                ? trim($validated['reason'])
                : null,
            'status' => 'pending',
            'due_at' => now()->addHours(48),
        ]);

        return response()->json([
            'data' => [
                'id' => $req->id,
                'target_type' => $req->target_type,
                'team_id' => $req->team_id,
                'status' => $req->status,
                'due_at' => $req->due_at?->toIso8601String(),
            ],
            'message' => 'Pedido de eliminação enviado com sucesso. O Backoffice irá responder dentro de 48 horas.',
        ], 201);
    }
}

<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Player\UpsertPlayerProfileRequest;
use App\Http\Resources\Api\V1\MatchResource;
use App\Http\Resources\Api\V1\PlayerProfileResource;
use App\Http\Resources\Api\V1\TeamResource;
use App\Models\GameMatch;
use App\Models\PlayerProfile;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class PlayerController extends Controller
{
    public function store(UpsertPlayerProfileRequest $request): JsonResponse
    {
        $user = $request->user();

        $profile = PlayerProfile::query()->updateOrCreate(
            ['user_id' => $user->id],
            $request->validated()
        );

        if ($user->onboarding_completed_at === null) {
            $user->forceFill([
                'name' => $profile->full_name,
                'onboarding_completed_at' => now(),
            ])->save();
        }

        return response()->json([
            'data' => new PlayerProfileResource($profile->load(['province', 'municipality'])),
            'message' => 'Perfil de jogador criado com sucesso.',
        ], 201);
    }

    public function me(Request $request): JsonResponse
    {
        $profile = PlayerProfile::query()
            ->with(['province', 'municipality'])
            ->where('user_id', $request->user()->id)
            ->firstOrFail();

        return response()->json([
            'data' => new PlayerProfileResource($profile),
        ]);
    }

    public function update(UpsertPlayerProfileRequest $request): JsonResponse
    {
        $profile = PlayerProfile::query()
            ->where('user_id', $request->user()->id)
            ->firstOrFail();

        $profile->fill($request->validated())->save();

        if ($request->filled('full_name')) {
            $request->user()->forceFill(['name' => $profile->full_name])->save();
        }

        return response()->json([
            'data' => new PlayerProfileResource($profile->fresh(['province', 'municipality'])),
            'message' => 'Perfil actualizado com sucesso.',
        ]);
    }

    public function uploadPhoto(Request $request): JsonResponse
    {
        $request->validate([
            'photo' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:5120'],
        ]);

        $profile = PlayerProfile::query()
            ->where('user_id', $request->user()->id)
            ->firstOrFail();

        if ($profile->photo_path) {
            Storage::disk('public')->delete($profile->photo_path);
        }

        $file = $request->file('photo');
        $filename = Str::uuid().'.'.$file->extension();
        $path = $file->storeAs('avatars', $filename, 'public');

        $profile->forceFill(['photo_path' => $path])->save();

        return response()->json([
            'data' => new PlayerProfileResource($profile->fresh(['province', 'municipality'])),
            'message' => 'Fotografia actualizada com sucesso.',
        ]);
    }

    public function show(int $userId): JsonResponse
    {
        $profile = PlayerProfile::query()
            ->whereHas('user', fn ($u) => $u->where('status', 'active'))
            ->with(['province', 'municipality'])
            ->where('user_id', $userId)
            ->firstOrFail();

        return response()->json([
            'data' => new PlayerProfileResource($profile),
        ]);
    }

    public function teams(Request $request, int $userId): JsonResponse
    {
        $user = User::query()->findOrFail($userId);
        $teams = $user->teams()->with(['province', 'municipality', 'favoriteField'])->get();

        $payload = $teams->map(function ($team) use ($request) {
            return [
                ...(new TeamResource($team))->toArray($request),
                'viewer_context' => [
                    'role' => $team->pivot?->role ?? 'member',
                ],
            ];
        });

        return response()->json([
            'data' => $payload,
        ]);
    }

    public function matches(int $userId): JsonResponse
    {
        $user = User::query()->findOrFail($userId);
        $teamIds = $user->memberships()->pluck('team_id')->unique()->all();

        $matches = GameMatch::query()
            ->with(['invitingTeam', 'invitedTeam', 'result'])
            ->where('status', 'realized')
            ->whereHas('result', fn ($q) => $q->where('status', 'confirmed'))
            ->where(function ($q) use ($teamIds, $userId) {
                if (! empty($teamIds)) {
                    $q->whereIn('inviting_team_id', $teamIds)
                        ->orWhereIn('invited_team_id', $teamIds)
                        ->orWhereHas('openParticipants', fn ($op) => $op->where('user_id', $userId));
                } else {
                    $q->whereHas('openParticipants', fn ($op) => $op->where('user_id', $userId));
                }
            })
            ->orderByDesc('scheduled_at')
            ->paginate(20);

        return MatchResource::collection($matches)->response();
    }
}

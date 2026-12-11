<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\MatchResource;
use App\Http\Resources\Api\V1\PlayerProfileResource;
use App\Http\Resources\Api\V1\TeamResource;
use App\Models\GameMatch;
use App\Models\PlayerProfile;
use App\Models\Team;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DiscoveryController extends Controller
{
    public function teams(Request $request): JsonResponse
    {
        $userProfile = $request->user()->playerProfile;

        $query = Team::query()
            ->whereHas('activeManagers', fn ($m) => $m->whereHas('user', fn ($u) => $u->where('status', 'active')))
            ->with(['province', 'municipality', 'favoriteField'])
            ->withCount('receivedRatings')
            ->withAvg('receivedRatings', 'rating');

        if ($request->filled('province_id')) {
            $query->where('province_id', $request->integer('province_id'));
        }
        if ($request->filled('municipality_id')) {
            $query->where('municipality_id', $request->integer('municipality_id'));
        }
        if ($request->filled('q')) {
            $term = trim((string) $request->string('q'));
            $query->where('name', 'like', "%{$term}%");
        }
        if ($request->boolean('accepting_players')) {
            $query->where('is_accepting_players', true);
        }
        if ($request->filled('official')) {
            $query->where('is_official', $request->boolean('official'));
        }
        if ($request->filled('day')) {
            $day = (string) $request->string('day');
            $query->whereJsonContains('available_days', $day);
        }

        // Prioritize user's selected municipality and province
        if ($userProfile) {
            $query->orderByRaw(
                'CASE WHEN municipality_id = ? THEN 0 WHEN province_id = ? THEN 1 ELSE 2 END',
                [$userProfile->municipality_id, $userProfile->province_id]
            );
        }

        $teams = $query->orderByDesc('matches_count')->paginate(12);

        return TeamResource::collection($teams)->response();
    }

    public function players(Request $request): JsonResponse
    {
        $userProfile = $request->user()->playerProfile;

        $query = PlayerProfile::query()
            ->whereHas('user', fn ($u) => $u->where('status', 'active'))
            ->with(['province', 'municipality']);

        if ($request->filled('province_id')) {
            $query->where('province_id', $request->integer('province_id'));
        }
        if ($request->filled('municipality_id')) {
            $query->where('municipality_id', $request->integer('municipality_id'));
        }
        if ($request->filled('position')) {
            $query->where('position', (string) $request->string('position'));
        }
        if ($request->filled('q')) {
            $term = trim((string) $request->string('q'));
            $query->where('full_name', 'like', "%{$term}%");
        }

        if ($userProfile) {
            $query->orderByRaw(
                'CASE WHEN municipality_id = ? THEN 0 WHEN province_id = ? THEN 1 ELSE 2 END',
                [$userProfile->municipality_id, $userProfile->province_id]
            );
        }

        $players = $query->orderByDesc('matches_count')->paginate(12);

        return PlayerProfileResource::collection($players)->response();
    }

    public function opportunities(Request $request): JsonResponse
    {
        $query = GameMatch::query()
            ->with([
                'invitingTeam.province',
                'invitingTeam.municipality',
                'invitedTeam.province',
                'invitedTeam.municipality',
                'field',
                'result',
            ])
            ->withCount('openParticipants')
            ->where('is_open_for_players', true)
            ->whereIn('status', ['proposed', 'confirmed'])
            ->whereDoesntHave('result')
            ->where('scheduled_at', '>=', now());

        if ($request->filled('province_id')) {
            $provinceId = $request->integer('province_id');
            $query->where(function ($q) use ($provinceId) {
                $q->whereHas('field', fn ($f) => $f->where('province_id', $provinceId))
                    ->orWhereHas('invitingTeam', fn ($t) => $t->where('province_id', $provinceId))
                    ->orWhereHas('invitedTeam', fn ($t) => $t->where('province_id', $provinceId));
            });
        }

        if ($request->filled('municipality_id')) {
            $municipalityId = $request->integer('municipality_id');
            $query->where(function ($q) use ($municipalityId) {
                $q->whereHas('field', fn ($f) => $f->where('municipality_id', $municipalityId))
                    ->orWhereHas('invitingTeam', fn ($t) => $t->where('municipality_id', $municipalityId))
                    ->orWhereHas('invitedTeam', fn ($t) => $t->where('municipality_id', $municipalityId));
            });
        }

        if ($request->filled('q')) {
            $term = trim((string) $request->string('q'));
            $query->where(function ($q) use ($term) {
                $q->where('field_name', 'like', "%{$term}%")
                    ->orWhereHas('invitingTeam', fn ($t) => $t->where('name', 'like', "%{$term}%"))
                    ->orWhereHas('invitedTeam', fn ($t) => $t->where('name', 'like', "%{$term}%"));
            });
        }

        $matches = $query->orderBy('scheduled_at')->paginate(12);

        return MatchResource::collection($matches)->response();
    }
}

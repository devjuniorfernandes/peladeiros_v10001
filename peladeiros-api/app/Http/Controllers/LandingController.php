<?php

namespace App\Http\Controllers;

use App\Models\AppSetting;
use App\Models\Field;
use App\Models\GameMatch;
use App\Models\PlayerProfile;
use App\Models\Province;
use App\Models\Team;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class LandingController extends Controller
{
    public function index(): View
    {
        $payload = $this->collectStats();
        $metrics = $payload['metrics'];
        $growthSeries = $payload['growth_series'];
        $provinces = collect();

        try {
            $provinces = Province::query()
                ->where('is_active', true)
                ->with(['municipalities' => fn ($q) => $q->where('is_active', true)->orderBy('name')])
                ->orderBy('name')
                ->get(['id', 'name', 'code']);
        } catch (\Throwable) {
            // Keep empty list if DB is not ready
        }

        $appConfig = AppSetting::appDistributionConfig();

        return view('landing', compact('metrics', 'growthSeries', 'provinces', 'appConfig'));
    }

    public function publicAppConfig(): JsonResponse
    {
        return response()->json([
            'data' => AppSetting::appDistributionConfig(),
        ]);
    }

    public function publicStats(): JsonResponse
    {
        return response()->json([
            'data' => $this->collectStats(),
        ]);
    }

    public function publicMatches(Request $request): JsonResponse
    {
        $type = (string) $request->string('type', 'upcoming');
        $provinceId = $request->filled('province_id') ? $request->integer('province_id') : null;
        $municipalityId = $request->filled('municipality_id') ? $request->integer('municipality_id') : null;

        try {
            $query = GameMatch::query()
                ->with([
                    'invitingTeam.province',
                    'invitingTeam.municipality',
                    'invitedTeam.province',
                    'invitedTeam.municipality',
                    'field',
                    'result',
                ])
                ->withCount('openParticipants');

            if ($type === 'results') {
                $query->where('status', 'realized')
                    ->whereHas('result', fn ($r) => $r->where('status', 'confirmed'))
                    ->orderByDesc('scheduled_at');
            } else {
                $query->whereIn('status', ['proposed', 'confirmed'])
                    ->where('scheduled_at', '>=', now())
                    ->whereDoesntHave('result', fn ($r) => $r->where('status', 'confirmed'))
                    ->orderBy('scheduled_at');
            }

            if ($provinceId !== null) {
                $query->where(function ($q) use ($provinceId) {
                    $q->whereHas('field', fn ($f) => $f->where('province_id', $provinceId))
                        ->orWhereHas('invitingTeam', fn ($t) => $t->where('province_id', $provinceId))
                        ->orWhereHas('invitedTeam', fn ($t) => $t->where('province_id', $provinceId));
                });
            }

            if ($municipalityId !== null) {
                $query->where(function ($q) use ($municipalityId) {
                    $q->whereHas('field', fn ($f) => $f->where('municipality_id', $municipalityId))
                        ->orWhereHas('invitingTeam', fn ($t) => $t->where('municipality_id', $municipalityId))
                        ->orWhereHas('invitedTeam', fn ($t) => $t->where('municipality_id', $municipalityId));
                });
            }

            $matches = $query->limit(10)->get()->map(function (GameMatch $m) {
                $prov = $m->invitingTeam?->province?->name ?? '';
                $mun = $m->invitingTeam?->municipality?->name ?? '';
                $location = trim(($mun ? $mun.', ' : '').$prov);

                return [
                    'id' => $m->id,
                    'inviting_team' => $m->invitingTeam?->name ?? 'Equipa A',
                    'invited_team' => $m->invitedTeam?->name ?? 'Equipa B',
                    'match_date' => $m->match_date?->format('d/m/Y') ?? '',
                    'match_time' => substr((string) $m->match_time, 0, 5),
                    'field_name' => $m->field_name,
                    'location' => $location ?: 'Angola',
                    'status' => $m->status,
                    'is_open_for_players' => (bool) $m->is_open_for_players,
                    'open_participants_count' => (int) $m->open_participants_count,
                    'open_slots_limit' => $m->open_slots_limit,
                    'score' => $m->result && $m->result->status === 'confirmed'
                        ? "{$m->result->inviting_team_score} – {$m->result->invited_team_score}"
                        : null,
                ];
            });

            return response()->json(['data' => $matches]);
        } catch (\Throwable) {
            return response()->json(['data' => []]);
        }
    }

    /**
     * @return array{metrics: array<string, int>, growth_series: array<int, array{label: string, total: int}>, updated_at: string}
     */
    private function collectStats(): array
    {
        $metrics = [
            'players' => 0,
            'teams' => 0,
            'official_teams' => 0,
            'fields' => 0,
            'matches_total' => 0,
            'matches_realized' => 0,
            'open_matches' => 0,
        ];
        $growthSeries = [];

        try {
            $metrics = [
                'players' => PlayerProfile::query()->count(),
                'teams' => Team::query()->count(),
                'official_teams' => Team::query()->where('is_official', true)->count(),
                'fields' => Field::query()->count(),
                'matches_total' => GameMatch::query()->count(),
                'matches_realized' => GameMatch::query()->where('status', 'realized')->count(),
                'open_matches' => GameMatch::query()
                    ->where('is_open_for_players', true)
                    ->whereIn('status', ['proposed', 'confirmed'])
                    ->count(),
            ];

            for ($i = 6; $i >= 0; $i--) {
                $dayEnd = now()->subDays($i)->endOfDay();
                $cumulative = PlayerProfile::query()->where('created_at', '<=', $dayEnd)->count()
                    + Team::query()->where('created_at', '<=', $dayEnd)->count()
                    + GameMatch::query()->where('created_at', '<=', $dayEnd)->count();

                $growthSeries[] = [
                    'label' => $i === 0 ? 'Hoje' : $dayEnd->format('d/m'),
                    'total' => $cumulative,
                ];
            }
        } catch (\Throwable) {
            for ($i = 6; $i >= 0; $i--) {
                $growthSeries[] = ['label' => now()->subDays($i)->format('d/m'), 'total' => 0];
            }
        }

        return [
            'metrics' => $metrics,
            'growth_series' => $growthSeries,
            'updated_at' => now()->format('H:i:s'),
        ];
    }
}

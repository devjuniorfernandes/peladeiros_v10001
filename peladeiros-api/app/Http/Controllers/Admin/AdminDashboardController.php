<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\DeletionRequest;
use App\Models\Field;
use App\Models\GameMatch;
use App\Models\MatchResult;
use App\Models\PlayerProfile;
use App\Models\Province;
use App\Models\Team;
use App\Models\TeamReport;
use App\Models\User;
use Illuminate\View\View;

class AdminDashboardController extends Controller
{
    public function index(): View
    {
        $stats = [
            'users_total' => User::query()->count(),
            'players_total' => PlayerProfile::query()->count(),
            'teams_total' => Team::query()->count(),
            'teams_official' => Team::query()->where('is_official', true)->count(),
            'fields_total' => Field::query()->count(),
            'fields_official' => Field::query()->where('is_verified', true)->count(),
            'matches_total' => GameMatch::query()->count(),
            'matches_open' => GameMatch::query()
                ->where('is_open_for_players', true)
                ->whereIn('status', ['proposed', 'confirmed'])
                ->count(),
            'matches_realized' => GameMatch::query()->where('status', 'realized')->count(),
            'results_contested' => MatchResult::query()->where('status', 'contested')->count(),
            'reports_pending' => TeamReport::query()->where('status', 'pending')->count(),
            'deletion_requests_pending' => DeletionRequest::query()->where('status', 'pending')->count(),
        ];

        $contestedMatches = GameMatch::query()
            ->with(['invitingTeam', 'invitedTeam', 'result'])
            ->whereHas('result', fn ($q) => $q->where('status', 'contested'))
            ->orderByDesc('updated_at')
            ->limit(6)
            ->get();

        $recentMatches = GameMatch::query()
            ->with(['invitingTeam', 'invitedTeam', 'result'])
            ->orderByDesc('created_at')
            ->limit(8)
            ->get();

        $topProvinces = Province::query()
            ->withCount(['teams', 'playerProfiles'])
            ->orderByDesc('teams_count')
            ->limit(6)
            ->get();

        return view('admin.dashboard', compact('stats', 'contestedMatches', 'recentMatches', 'topProvinces'));
    }
}

<?php

namespace Tests\Feature;

use App\Models\Municipality;
use App\Models\Province;
use App\Models\User;
use Database\Seeders\AngolaLocationsSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class MatchPostGameRulesTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(AngolaLocationsSeeder::class);
    }

    public function test_completed_matches_leave_upcoming_close_open_slots_and_allow_team_rating(): void
    {
        $luanda = Province::query()->where('code', 'LUA')->firstOrFail();
        $talatona = Municipality::query()->where('province_id', $luanda->id)->where('name', 'Talatona')->firstOrFail();

        $adminA = User::query()->create(['email' => 'post_a@peladeiros.ao', 'password' => 'secret123']);
        $adminB = User::query()->create(['email' => 'post_b@peladeiros.ao', 'password' => 'secret123']);
        $outsider = User::query()->create(['email' => 'post_out@peladeiros.ao', 'password' => 'secret123']);

        $teamA = $this->actingAs($adminA, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Rangel FC',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa do Rangel.',
        ])->assertCreated()->json('data.id');

        $teamB = $this->actingAs($adminB, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Sambizanga FC',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa do Sambizanga.',
        ])->assertCreated()->json('data.id');

        $matchId = $this->actingAs($adminA, 'sanctum')->postJson('/api/v1/matches', [
            'inviting_team_id' => $teamA,
            'invited_team_id' => $teamB,
            'match_date' => now()->addDays(2)->format('Y-m-d'),
            'match_time' => '19:00',
            'field_name' => 'Campo do Rangel',
            'is_open_for_players' => true,
        ])->assertCreated()->json('data.id');

        // Accept match
        $this->actingAs($adminB, 'sanctum')->postJson("/api/v1/matches/{$matchId}/accept")->assertOk();

        // Cannot rate before realized
        $this->actingAs($adminA, 'sanctum')
            ->postJson("/api/v1/matches/{$matchId}/rate-team", ['rating' => 5])
            ->assertUnprocessable();

        // Submit result -> closes open slots & triggers attention flag
        $submitRes = $this->actingAs($adminA, 'sanctum')->postJson("/api/v1/matches/{$matchId}/result", [
            'inviting_team_score' => 3,
            'invited_team_score' => 2,
        ])->assertOk();

        $submitRes->assertJsonPath('data.is_open_for_players', false);
        $submitRes->assertJsonPath('data.needs_result_attention', true);
        $submitRes->assertJsonPath('data.allowed_actions.can_toggle_open_slots', false);

        // Home shows match in matches_awaiting_result
        $this->actingAs($adminB, 'sanctum')
            ->getJson('/api/v1/home')
            ->assertOk()
            ->assertJsonCount(1, 'data.matches_awaiting_result');

        // Cannot re-open slots after result submitted
        $this->actingAs($adminA, 'sanctum')
            ->patchJson("/api/v1/matches/{$matchId}/open-slots", ['is_open_for_players' => true])
            ->assertUnprocessable();

        // Confirm result -> match becomes realized
        $this->actingAs($adminB, 'sanctum')
            ->postJson("/api/v1/matches/{$matchId}/result/confirm")
            ->assertOk()
            ->assertJsonPath('data.status', 'realized')
            ->assertJsonPath('data.needs_result_attention', false);

        // Completed match must NOT appear in upcoming_match on /home or /teams/{id}
        $this->actingAs($adminA, 'sanctum')
            ->getJson('/api/v1/home')
            ->assertOk()
            ->assertJsonPath('data.upcoming_match', null)
            ->assertJsonCount(0, 'data.matches_awaiting_result');

        $this->actingAs($adminA, 'sanctum')
            ->getJson("/api/v1/teams/{$teamA}")
            ->assertOk()
            ->assertJsonPath('data.upcoming_match', null);

        // Outsider cannot rate
        $this->actingAs($outsider, 'sanctum')
            ->postJson("/api/v1/matches/{$matchId}/rate-team", ['rating' => 4])
            ->assertForbidden();

        // Admin A rates Team B (5 stars)
        $this->actingAs($adminA, 'sanctum')
            ->postJson("/api/v1/matches/{$matchId}/rate-team", [
                'rating' => 5,
                'comment' => 'Jogo limpo e pontual!',
            ])
            ->assertOk()
            ->assertJsonPath('data.viewer_rating.rating', 5)
            ->assertJsonPath('data.viewer_rating.rated_team_id', $teamB);

        // Team B shows rating average 5.0
        $this->actingAs($adminA, 'sanctum')
            ->getJson("/api/v1/teams/{$teamB}")
            ->assertOk()
            ->assertJsonPath('data.rating_average', 5)
            ->assertJsonPath('data.ratings_count', 1);
    }
}

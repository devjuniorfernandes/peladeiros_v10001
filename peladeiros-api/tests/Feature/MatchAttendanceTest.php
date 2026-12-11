<?php

namespace Tests\Feature;

use App\Models\Municipality;
use App\Models\Province;
use App\Models\User;
use Database\Seeders\AngolaLocationsSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class MatchAttendanceTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(AngolaLocationsSeeder::class);
    }

    public function test_team_members_can_rsvp_on_confirmed_matches_and_admins_can_toggle_open_slots(): void
    {
        $luanda = Province::query()->where('code', 'LUA')->firstOrFail();
        $talatona = Municipality::query()->where('province_id', $luanda->id)->where('name', 'Talatona')->firstOrFail();

        $adminA = User::query()->create(['email' => 'rsvp_a@peladeiros.ao', 'password' => 'secret123']);
        $adminB = User::query()->create(['email' => 'rsvp_b@peladeiros.ao', 'password' => 'secret123']);
        $outsider = User::query()->create(['email' => 'rsvp_out@peladeiros.ao', 'password' => 'secret123']);

        $teamA = $this->actingAs($adminA, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Maianga FC',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa de Maianga.',
        ])->assertCreated()->json('data.id');

        $teamB = $this->actingAs($adminB, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Kilamba FC',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa do Kilamba.',
        ])->assertCreated()->json('data.id');

        $matchId = $this->actingAs($adminA, 'sanctum')->postJson('/api/v1/matches', [
            'inviting_team_id' => $teamA,
            'invited_team_id' => $teamB,
            'match_date' => now()->addDays(2)->format('Y-m-d'),
            'match_time' => '18:30',
            'field_name' => 'Campo da Maianga',
        ])->assertCreated()->json('data.id');

        // RSVP blocked while match is still proposed
        $this->actingAs($adminA, 'sanctum')
            ->postJson("/api/v1/matches/{$matchId}/attendance", ['status' => 'going'])
            ->assertUnprocessable();

        // Confirm the match
        $this->actingAs($adminB, 'sanctum')
            ->postJson("/api/v1/matches/{$matchId}/accept")
            ->assertOk();

        // Outsider cannot RSVP
        $this->actingAs($outsider, 'sanctum')
            ->postJson("/api/v1/matches/{$matchId}/attendance", ['status' => 'going'])
            ->assertForbidden();

        // Admin A confirms going
        $this->actingAs($adminA, 'sanctum')
            ->postJson("/api/v1/matches/{$matchId}/attendance", ['status' => 'going'])
            ->assertOk()
            ->assertJsonPath('data.viewer_attendance', 'going')
            ->assertJsonPath('data.attendance_summary.going_count', 1)
            ->assertJsonPath('data.attendance_summary.not_going_count', 0);

        // Admin B marks not going
        $this->actingAs($adminB, 'sanctum')
            ->postJson("/api/v1/matches/{$matchId}/attendance", ['status' => 'not_going'])
            ->assertOk()
            ->assertJsonPath('data.viewer_attendance', 'not_going')
            ->assertJsonPath('data.attendance_summary.going_count', 1)
            ->assertJsonPath('data.attendance_summary.not_going_count', 1);

        // Outsider cannot toggle open slots
        $this->actingAs($outsider, 'sanctum')
            ->patchJson("/api/v1/matches/{$matchId}/open-slots", ['is_open_for_players' => true])
            ->assertForbidden();

        // Admin A opens slots after checking attendance
        $this->actingAs($adminA, 'sanctum')
            ->patchJson("/api/v1/matches/{$matchId}/open-slots", [
                'is_open_for_players' => true,
                'open_slots_limit' => 3,
            ])
            ->assertOk()
            ->assertJsonPath('data.is_open_for_players', true)
            ->assertJsonPath('data.open_slots_limit', 3);
    }
}

<?php

namespace Tests\Feature;

use App\Models\Field;
use App\Models\Municipality;
use App\Models\Province;
use App\Models\Team;
use App\Models\TeamMembership;
use App\Models\User;
use Database\Seeders\AngolaLocationsSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class OpenMatchesAndOfficialTeamsTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(AngolaLocationsSeeder::class);
    }

    public function test_official_teams_differ_from_player_created_teams_and_filter_by_location(): void
    {
        $luanda = Province::query()->where('code', 'LUA')->firstOrFail();
        $talatona = Municipality::query()->where('province_id', $luanda->id)->where('name', 'Talatona')->firstOrFail();
        $benguela = Province::query()->where('code', 'BGU')->firstOrFail();
        $lobito = Municipality::query()->where('province_id', $benguela->id)->where('name', 'Lobito')->firstOrFail();

        $player = User::query()->create(['email' => 'player@peladeiros.ao', 'password' => 'secret123']);

        $created = $this->actingAs($player, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Bairro Azul FC',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa criada por jogador.',
        ])->assertCreated();

        $created->assertJsonPath('data.is_official', false);

        // Official team marked in DB
        $official = Team::query()->create([
            'created_by_user_id' => $player->id,
            'name' => 'Clube Oficial Luanda',
            'slug' => 'clube-oficial-luanda',
            'province_id' => $benguela->id,
            'municipality_id' => $lobito->id,
            'description' => 'Equipa oficial da liga.',
            'is_official' => true,
            'active_players_count' => 11,
        ]);

        TeamMembership::query()->create([
            'team_id' => $official->id,
            'user_id' => $player->id,
            'role' => 'manager',
            'status' => 'active',
            'joined_at' => now(),
        ]);

        // Filter official only
        $this->actingAs($player, 'sanctum')
            ->getJson('/api/v1/discovery/teams?official=1')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $official->id)
            ->assertJsonPath('data.0.is_official', true);

        // Filter player-created only
        $this->actingAs($player, 'sanctum')
            ->getJson('/api/v1/discovery/teams?official=0')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Bairro Azul FC')
            ->assertJsonPath('data.0.is_official', false);

        // Filter by province and municipality
        $this->actingAs($player, 'sanctum')
            ->getJson("/api/v1/discovery/teams?province_id={$benguela->id}&municipality_id={$lobito->id}")
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $official->id);
    }

    public function test_open_matches_in_vagas_and_admin_only_match_creation(): void
    {
        $luanda = Province::query()->where('code', 'LUA')->firstOrFail();
        $talatona = Municipality::query()->where('province_id', $luanda->id)->where('name', 'Talatona')->firstOrFail();
        $benguela = Province::query()->where('code', 'BGU')->firstOrFail();
        $lobito = Municipality::query()->where('province_id', $benguela->id)->where('name', 'Lobito')->firstOrFail();

        $adminA = User::query()->create(['email' => 'adminA@peladeiros.ao', 'password' => 'secret123']);
        $adminB = User::query()->create(['email' => 'adminB@peladeiros.ao', 'password' => 'secret123']);
        $externalPlayer = User::query()->create(['email' => 'livre@peladeiros.ao', 'password' => 'secret123']);

        $teamA = $this->actingAs($adminA, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Equipa A',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa de Talatona.',
        ])->assertCreated()->json('data.id');

        $teamB = $this->actingAs($adminB, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Equipa B',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa convidada.',
        ])->assertCreated()->json('data.id');

        // External player cannot schedule a match for Team A
        $this->actingAs($externalPlayer, 'sanctum')->postJson('/api/v1/matches', [
            'inviting_team_id' => $teamA,
            'invited_team_id' => $teamB,
            'match_date' => now()->addDays(2)->format('Y-m-d'),
            'match_time' => '19:00',
            'field_name' => 'Campo da Samba',
        ])->assertForbidden();

        // Admin A schedules an open match (Vagas abertas)
        $matchRes = $this->actingAs($adminA, 'sanctum')->postJson('/api/v1/matches', [
            'inviting_team_id' => $teamA,
            'invited_team_id' => $teamB,
            'match_date' => now()->addDays(2)->format('Y-m-d'),
            'match_time' => '20:00',
            'field_name' => 'Campo do Kilamba',
            'is_open_for_players' => true,
            'open_slots_limit' => 2,
        ])->assertCreated();

        $matchId = $matchRes->json('data.id');
        $matchRes->assertJsonPath('data.is_open_for_players', true);
        $matchRes->assertJsonPath('data.open_slots_limit', 2);

        // External player does NOT see this match in /matches (only team matches)
        $this->actingAs($externalPlayer, 'sanctum')
            ->getJson('/api/v1/matches')
            ->assertOk()
            ->assertJsonCount(0, 'data');

        // External player DOES see this open match in /discovery/opportunities (Vagas) filtered by province & municipality
        $this->actingAs($externalPlayer, 'sanctum')
            ->getJson("/api/v1/discovery/opportunities?province_id={$luanda->id}&municipality_id={$talatona->id}")
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $matchId)
            ->assertJsonPath('data.0.allowed_actions.can_join_open_match', true);

        // Different province returns empty
        $this->actingAs($externalPlayer, 'sanctum')
            ->getJson("/api/v1/discovery/opportunities?province_id={$benguela->id}&municipality_id={$lobito->id}")
            ->assertOk()
            ->assertJsonCount(0, 'data');

        // External player joins the open match
        $this->actingAs($externalPlayer, 'sanctum')
            ->postJson("/api/v1/matches/{$matchId}/join")
            ->assertOk()
            ->assertJsonPath('data.open_participants_count', 1)
            ->assertJsonPath('data.is_viewer_joined', true)
            ->assertJsonPath('data.allowed_actions.can_leave_open_match', true);

        // Joined open match appears in /home
        $this->actingAs($externalPlayer, 'sanctum')
            ->getJson('/api/v1/home')
            ->assertOk()
            ->assertJsonCount(1, 'data.joined_open_matches')
            ->assertJsonPath('data.joined_open_matches.0.id', $matchId);

        // External player leaves the open match
        $this->actingAs($externalPlayer, 'sanctum')
            ->deleteJson("/api/v1/matches/{$matchId}/join")
            ->assertOk()
            ->assertJsonPath('data.open_participants_count', 0)
            ->assertJsonPath('data.is_viewer_joined', false);
    }

    public function test_team_admin_can_create_team_field_distinguished_from_official_fields(): void
    {
        $luanda = Province::query()->where('code', 'LUA')->firstOrFail();
        $talatona = Municipality::query()->where('province_id', $luanda->id)->where('name', 'Talatona')->firstOrFail();

        $admin = User::query()->create(['email' => 'field_admin@peladeiros.ao', 'password' => 'secret123']);
        $other = User::query()->create(['email' => 'field_other@peladeiros.ao', 'password' => 'secret123']);

        $teamId = $this->actingAs($admin, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Viana FC',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa de Viana.',
        ])->assertCreated()->json('data.id');

        // Official field
        Field::query()->create([
            'name' => 'Estádio Oficial 11 de Novembro',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'is_verified' => true,
        ]);

        // Non-admin cannot create field for team
        $this->actingAs($other, 'sanctum')->postJson('/api/v1/fields', [
            'name' => 'Campo Proibido',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'team_id' => $teamId,
        ])->assertForbidden();

        // Admin creates team field
        $this->actingAs($admin, 'sanctum')->postJson('/api/v1/fields', [
            'name' => 'Campo do Bairro Viana',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'team_id' => $teamId,
        ])->assertCreated()
            ->assertJsonPath('data.is_official', false)
            ->assertJsonPath('data.team_id', $teamId)
            ->assertJsonPath('data.team_name', 'Viana FC');

        // Filter team fields vs official fields
        $this->actingAs($admin, 'sanctum')
            ->getJson("/api/v1/fields?team_id={$teamId}")
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.is_official', false);

        $this->actingAs($admin, 'sanctum')
            ->getJson('/api/v1/fields?official=1')
            ->assertOk()
            ->assertJsonPath('data.0.is_official', true);
    }
}

<?php

namespace Tests\Feature;

use App\Models\DeletionRequest;
use App\Models\Municipality;
use App\Models\PlayerProfile;
use App\Models\Province;
use App\Models\Team;
use App\Models\TeamMembership;
use App\Models\User;
use App\Services\AuthService;
use Database\Seeders\AngolaLocationsSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DeletionRequestsAndOrphanTeamsTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(AngolaLocationsSeeder::class);
    }

    private function createUserWithProfile(string $name, string $email, int $provinceId, int $municipalityId, bool $isAdmin = false): User
    {
        $user = User::query()->create([
            'name' => $name,
            'email' => $email,
            'password' => 'secret123',
            'status' => 'active',
            'is_admin' => $isAdmin,
        ]);

        PlayerProfile::query()->create([
            'user_id' => $user->id,
            'full_name' => $name,
            'province_id' => $provinceId,
            'municipality_id' => $municipalityId,
            'position' => 'midfielder',
        ]);

        return $user;
    }

    public function test_deleting_member_removes_from_roster_without_null_crash_and_hides_orphan_team(): void
    {
        $luanda = Province::query()->where('code', 'LUA')->firstOrFail();
        $talatona = Municipality::query()->where('province_id', $luanda->id)->where('name', 'Talatona')->firstOrFail();

        $captain = $this->createUserWithProfile('Capitão Teste', 'capitao@peladeiros.ao', $luanda->id, $talatona->id);
        $member = $this->createUserWithProfile('Jogador Removido', 'removido@peladeiros.ao', $luanda->id, $talatona->id);
        $viewer = $this->createUserWithProfile('Observador', 'viewer@peladeiros.ao', $luanda->id, $talatona->id);

        $team = Team::query()->create([
            'created_by_user_id' => $captain->id,
            'name' => 'Kilamba United',
            'slug' => 'kilamba-united',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa de testes.',
            'active_players_count' => 2,
        ]);

        TeamMembership::query()->create([
            'team_id' => $team->id,
            'user_id' => $captain->id,
            'role' => 'manager',
            'status' => 'active',
            'joined_at' => now(),
        ]);

        TeamMembership::query()->create([
            'team_id' => $team->id,
            'user_id' => $member->id,
            'role' => 'member',
            'status' => 'active',
            'joined_at' => now(),
        ]);

        // Desactivar a conta do membro comum
        app(AuthService::class)->deactivateAccount($member);

        Sanctum::actingAs($viewer);

        // O plantel da equipa responde 200 OK sem erro null e sem o jogador eliminado
        $playersResponse = $this->getJson("/api/v1/teams/{$team->id}/players")
            ->assertOk();
        $this->assertCount(1, $playersResponse->json('data'));
        $this->assertSame($captain->id, $playersResponse->json('data.0.user_id'));

        // O contador da equipa foi actualizado para 1
        $this->assertSame(1, $team->fresh()->active_players_count);

        // O jogador eliminado não aparece em Descobrir
        $discoveryPlayers = $this->getJson('/api/v1/discovery/players')->assertOk();
        $playerIds = collect($discoveryPlayers->json('data'))->pluck('user_id')->all();
        $this->assertNotContains($member->id, $playerIds);

        // Agora desactivar o único administrador da equipa
        app(AuthService::class)->deactivateAccount($captain);

        // A equipa sem administrador activo foi automaticamente desactivada
        $this->assertTrue($team->fresh()->trashed());

        // A equipa deixa de aparecer em Descobrir Equipas e na Home
        $discoveryTeams = $this->getJson('/api/v1/discovery/teams')->assertOk();
        $teamIds = collect($discoveryTeams->json('data'))->pluck('id')->all();
        $this->assertNotContains($team->id, $teamIds);

        $homeResponse = $this->getJson('/api/v1/home')->assertOk();
        $homeTeamIds = collect($homeResponse->json('data.regional_teams'))->pluck('id')->all();
        $this->assertNotContains($team->id, $homeTeamIds);
    }

    public function test_deletion_request_48h_workflow_and_backoffice_orphan_team_management(): void
    {
        $luanda = Province::query()->where('code', 'LUA')->firstOrFail();
        $talatona = Municipality::query()->where('province_id', $luanda->id)->where('name', 'Talatona')->firstOrFail();

        $admin = $this->createUserWithProfile('Admin Geral', 'admin@peladeiros.ao', $luanda->id, $talatona->id, true);
        $captain = $this->createUserWithProfile('Gestor Equipa', 'gestor@peladeiros.ao', $luanda->id, $talatona->id);
        $replacementAdmin = $this->createUserWithProfile('Novo Gestor', 'novo@peladeiros.ao', $luanda->id, $talatona->id);

        $team = Team::query()->create([
            'created_by_user_id' => $captain->id,
            'name' => 'Maianga Stars',
            'slug' => 'maianga-stars',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa do bairro.',
            'active_players_count' => 1,
        ]);

        TeamMembership::query()->create([
            'team_id' => $team->id,
            'user_id' => $captain->id,
            'role' => 'manager',
            'status' => 'active',
            'joined_at' => now(),
        ]);

        // Utilizador sem permissão não pode pedir eliminação de equipa alheia
        Sanctum::actingAs($replacementAdmin);
        $this->postJson('/api/v1/deletion-requests', [
            'target_type' => 'team',
            'team_id' => $team->id,
            'reason' => 'Tentativa indevida',
        ])->assertForbidden();

        // Capitão pede eliminação da sua conta (prazo 48h)
        Sanctum::actingAs($captain);
        $accountReqResp = $this->postJson('/api/v1/deletion-requests', [
            'target_type' => 'account',
            'reason' => 'Vou pausar o futebol por uns meses.',
        ])->assertCreated();

        $accountReqId = $accountReqResp->json('data.id');
        $this->assertNotNull($accountReqResp->json('data.due_at'));

        // Segundo pedido duplicado pendente é bloqueado (422)
        $this->postJson('/api/v1/deletion-requests', [
            'target_type' => 'account',
        ])->assertStatus(422);

        // Capitão também pode consultar os seus pedidos
        $this->getJson('/api/v1/deletion-requests/mine')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        // Backoffice vê a página de pedidos de eliminação e aprova a eliminação da conta
        $this->actingAs($admin)
            ->get('/admin/deletion-requests')
            ->assertOk()
            ->assertSee('gestor@peladeiros.ao');

        $this->actingAs($admin)
            ->post("/admin/deletion-requests/{$accountReqId}", [
                'action' => 'approve',
                'admin_notes' => 'Conta encerrada conforme pedido dentro das 48h.',
            ])
            ->assertRedirect();

        $this->assertSame('approved', DeletionRequest::query()->findOrFail($accountReqId)->status);
        $this->assertSame('deleted', $captain->fresh()->status);
        // Como o capitão era o único administrador, a equipa ficou desactivada
        $this->assertTrue($team->fresh()->trashed());

        // Backoffice atribui um novo administrador à equipa desactivada -> equipa volta a ficar activa!
        $this->actingAs($admin)
            ->post("/admin/teams/{$team->id}/assign-admin", [
                'email' => $replacementAdmin->email,
            ])
            ->assertRedirect();

        $this->assertFalse($team->fresh()->trashed());
        $this->assertDatabaseHas('team_memberships', [
            'team_id' => $team->id,
            'user_id' => $replacementAdmin->id,
            'role' => 'manager',
            'status' => 'active',
        ]);

        // Backoffice desactiva a equipa -> desaparece imediatamente das listas dos jogadores e dos contadores
        $this->actingAs($admin)
            ->post("/admin/teams/{$team->id}/toggle-active")
            ->assertRedirect();

        Sanctum::actingAs($replacementAdmin);
        $this->getJson('/api/v1/my-teams')
            ->assertOk()
            ->assertJsonCount(0, 'data.managed_teams')
            ->assertJsonCount(0, 'data.member_teams');

        $this->getJson("/api/v1/players/{$replacementAdmin->id}/teams")
            ->assertOk()
            ->assertJsonCount(0, 'data');

        $this->assertSame(0, $replacementAdmin->playerProfile->fresh()->active_teams_count);

        // Backoffice elimina definitivamente a equipa dos dados
        $this->actingAs($admin)
            ->delete("/admin/teams/{$team->id}/force")
            ->assertRedirect('/admin/teams');

        $this->assertNull(Team::withTrashed()->find($team->id));
    }
}

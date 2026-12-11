<?php

namespace Tests\Feature;

use App\Contracts\PushNotificationDispatcherInterface;
use App\Models\Municipality;
use App\Models\Province;
use App\Models\User;
use Database\Seeders\AngolaLocationsSeeder;
use Database\Seeders\FieldsSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class TeamAndMembershipFlowTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([AngolaLocationsSeeder::class, FieldsSeeder::class]);

        $this->app->bind(PushNotificationDispatcherInterface::class, fn () => new class implements PushNotificationDispatcherInterface
        {
            public function sendToTokens(array $tokens, string $title, string $body, array $data = []): array
            {
                return [];
            }
        });
    }

    public function test_unified_account_membership_workflows_and_profile_rules(): void
    {
        $luanda = Province::query()->where('code', 'LUA')->firstOrFail();
        $talatona = Municipality::query()->where('province_id', $luanda->id)->where('name', 'Talatona')->firstOrFail();

        $manager = User::query()->create(['firebase_uid' => 'uid_mgr', 'phone_e164' => '+244923000001']);
        $player = User::query()->create(['firebase_uid' => 'uid_plr', 'phone_e164' => '+244923000002']);

        // Create player profiles
        $this->actingAs($manager, 'sanctum')->postJson('/api/v1/profile/player', [
            'full_name' => 'Júnior Fernandes',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'position' => 'midfielder',
            'bio' => 'Apaixonado por futebol e por peladas.',
        ])->assertCreated();

        $this->actingAs($player, 'sanctum')->postJson('/api/v1/profile/player', [
            'full_name' => 'Carlos Mendes',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'position' => 'forward',
        ])->assertCreated();

        // Manager creates Peladeiros FC
        $teamRes = $this->actingAs($manager, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Peladeiros FC',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa de futebol amador em Luanda.',
            'available_days' => ['mon', 'wed', 'fri', 'sat'],
        ])->assertCreated();

        $teamId = $teamRes->json('data.id');

        // Verify strict profile rules (no forbidden fields)
        $playerProfile = $this->actingAs($manager, 'sanctum')->getJson("/api/v1/players/{$manager->id}")->assertOk()->json('data');
        $this->assertArrayNotHasKey('rating', $playerProfile);
        $this->assertArrayNotHasKey('level', $playerProfile);
        $this->assertArrayNotHasKey('is_verified', $playerProfile);

        $teamProfile = $this->actingAs($player, 'sanctum')->getJson("/api/v1/teams/{$teamId}")->assertOk()->json('data');
        $this->assertArrayNotHasKey('foundation_date', $teamProfile);
        $this->assertArrayNotHasKey('gallery', $teamProfile);
        $this->assertArrayNotHasKey('wins', $teamProfile['statistics']);

        // Workflow 1: Player requests to join team
        $reqRes = $this->actingAs($player, 'sanctum')
            ->postJson("/api/v1/teams/{$teamId}/join-requests")
            ->assertCreated();
        $reqId = $reqRes->json('data.id');

        // Duplicate pending request blocked (409)
        $this->actingAs($player, 'sanctum')
            ->postJson("/api/v1/teams/{$teamId}/join-requests")
            ->assertStatus(409);

        // Player cannot self-approve their own request (403)
        $this->actingAs($player, 'sanctum')
            ->postJson("/api/v1/membership-requests/{$reqId}/accept")
            ->assertForbidden();

        // Manager approves request -> player becomes active member
        $this->actingAs($manager, 'sanctum')
            ->postJson("/api/v1/membership-requests/{$reqId}/accept")
            ->assertOk()
            ->assertJsonPath('data.status', 'accepted');

        $this->assertDatabaseHas('team_memberships', [
            'team_id' => $teamId,
            'user_id' => $player->id,
            'status' => 'active',
        ]);

        // Duplicate active membership request blocked (409)
        $this->actingAs($player, 'sanctum')
            ->postJson("/api/v1/teams/{$teamId}/join-requests")
            ->assertStatus(409);

        // Workflow 2: Second team invites the same player (multi-team support)
        $team2Id = $this->actingAs($manager, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Bairro FC',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Segunda equipa de peladas.',
        ])->assertCreated()->json('data.id');

        $inviteId = $this->actingAs($manager, 'sanctum')
            ->postJson("/api/v1/teams/{$team2Id}/invitations", ['player_user_id' => $player->id])
            ->assertCreated()
            ->json('data.id');

        $this->actingAs($player, 'sanctum')
            ->postJson("/api/v1/membership-requests/{$inviteId}/accept")
            ->assertOk();

        $this->actingAs($player, 'sanctum')
            ->getJson("/api/v1/players/{$player->id}")
            ->assertOk()
            ->assertJsonPath('data.statistics.teams', 2);
    }

    public function test_team_onboarding_sets_admin_name_and_admin_can_delete_team(): void
    {
        $luanda = Province::query()->where('code', 'LUA')->firstOrFail();
        $talatona = Municipality::query()->where('province_id', $luanda->id)->where('name', 'Talatona')->firstOrFail();

        $admin = User::query()->create(['email' => 'teamadmin@peladeiros.ao', 'password' => 'secret123']);
        $other = User::query()->create(['email' => 'outro@peladeiros.ao', 'password' => 'secret123']);

        $teamRes = $this->actingAs($admin, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Cazenga United',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa criada no onboarding.',
            'favorite_field_custom' => 'Campo da Cidadela',
            'available_days' => ['sat', 'sun'],
            'admin_name' => 'Carlos Manuel',
        ])->assertCreated();

        $teamId = $teamRes->json('data.id');
        $teamRes->assertJsonPath('data.favorite_field', 'Campo da Cidadela');

        // User name populated in /auth/me
        $this->actingAs($admin, 'sanctum')
            ->getJson('/api/v1/auth/me')
            ->assertOk()
            ->assertJsonPath('data.name', 'Carlos Manuel')
            ->assertJsonPath('data.managed_teams_count', 1);

        // Non-admin cannot delete team
        $this->actingAs($other, 'sanctum')
            ->deleteJson("/api/v1/teams/{$teamId}")
            ->assertForbidden();

        // Admin deletes team
        $this->actingAs($admin, 'sanctum')
            ->deleteJson("/api/v1/teams/{$teamId}")
            ->assertNoContent();

        $this->assertSoftDeleted('teams', ['id' => $teamId]);
    }
}

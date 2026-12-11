<?php

namespace Tests\Feature;

use App\Contracts\PushNotificationDispatcherInterface;
use App\Models\Field;
use App\Models\Municipality;
use App\Models\Province;
use App\Models\User;
use Database\Seeders\AngolaLocationsSeeder;
use Database\Seeders\FieldsSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class MatchAndResultFlowTest extends TestCase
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

    public function test_full_match_lifecycle_contestation_and_confirmed_statistics(): void
    {
        $luanda = Province::query()->where('code', 'LUA')->firstOrFail();
        $talatona = Municipality::query()->where('province_id', $luanda->id)->where('name', 'Talatona')->firstOrFail();
        $field = Field::query()->firstOrFail();

        $hostManager = User::query()->create(['firebase_uid' => 'uid_host', 'phone_e164' => '+244923100001']);
        $guestManager = User::query()->create(['firebase_uid' => 'uid_guest', 'phone_e164' => '+244923100002']);
        $outsider = User::query()->create(['firebase_uid' => 'uid_out', 'phone_e164' => '+244923100003']);

        foreach ([[$hostManager, 'Júnior Fernandes'], [$guestManager, 'Paulo Costa']] as [$u, $name]) {
            $this->actingAs($u, 'sanctum')->postJson('/api/v1/profile/player', [
                'full_name' => $name,
                'province_id' => $luanda->id,
                'municipality_id' => $talatona->id,
                'position' => 'midfielder',
            ])->assertCreated();
        }

        $hostTeamId = $this->actingAs($hostManager, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Peladeiros FC',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa anfitriã.',
        ])->assertCreated()->json('data.id');

        $guestTeamId = $this->actingAs($guestManager, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Kilamba FC',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa convidada.',
        ])->assertCreated()->json('data.id');

        // Outsider cannot create match on behalf of host team
        $this->actingAs($outsider, 'sanctum')->postJson('/api/v1/matches', [
            'inviting_team_id' => $hostTeamId,
            'invited_team_id' => $guestTeamId,
            'match_date' => now()->addDays(3)->format('Y-m-d'),
            'match_time' => '20:00',
            'field_id' => $field->id,
        ])->assertForbidden();

        // Host creates proposed match
        $matchId = $this->actingAs($hostManager, 'sanctum')->postJson('/api/v1/matches', [
            'inviting_team_id' => $hostTeamId,
            'invited_team_id' => $guestTeamId,
            'match_date' => now()->addDays(3)->format('Y-m-d'),
            'match_time' => '20:00',
            'field_id' => $field->id,
            'alternative_days' => ['wed', 'fri', 'sat'],
            'observations' => 'Jogo amigável 7x7.',
        ])->assertCreated()
            ->assertJsonPath('data.status', 'proposed')
            ->json('data.id');

        // Filters check: Sent vs Received
        $this->actingAs($hostManager, 'sanctum')->getJson('/api/v1/matches?filter=sent')->assertOk()->assertJsonCount(1, 'data');
        $this->actingAs($hostManager, 'sanctum')->getJson('/api/v1/matches?filter=received')->assertOk()->assertJsonCount(0, 'data');
        $this->actingAs($guestManager, 'sanctum')->getJson('/api/v1/matches?filter=received')->assertOk()->assertJsonCount(1, 'data');

        // Host cannot accept their own invite
        $this->actingAs($hostManager, 'sanctum')->postJson("/api/v1/matches/{$matchId}/accept")->assertForbidden();

        // Guest accepts -> confirmed
        $this->actingAs($guestManager, 'sanctum')->postJson("/api/v1/matches/{$matchId}/accept")
            ->assertOk()
            ->assertJsonPath('data.status', 'confirmed');

        // Host submits result 3 - 1 with 2 goals for hostManager
        $this->actingAs($hostManager, 'sanctum')->postJson("/api/v1/matches/{$matchId}/result", [
            'inviting_team_score' => 3,
            'invited_team_score' => 1,
            'goals' => [
                ['team_id' => $hostTeamId, 'player_user_id' => $hostManager->id, 'goals_count' => 2],
            ],
        ])->assertOk()->assertJsonPath('data.result.status', 'submitted');

        // Host CANNOT confirm its own submitted result
        $this->actingAs($hostManager, 'sanctum')->postJson("/api/v1/matches/{$matchId}/result/confirm")->assertForbidden();

        // Guest contests result -> MUST NOT finalize or update stats!
        $this->actingAs($guestManager, 'sanctum')->postJson("/api/v1/matches/{$matchId}/result/contest", [
            'reason' => 'O resultado correcto foi 2 - 1.',
        ])->assertOk()
            ->assertJsonPath('data.status', 'confirmed')
            ->assertJsonPath('data.result.status', 'contested');

        $this->actingAs($hostManager, 'sanctum')->getJson("/api/v1/teams/{$hostTeamId}")
            ->assertJsonPath('data.statistics.matches', 0);

        // Host resubmits corrected result 2 - 1 -> Guest confirms -> finalized & stats updated!
        $this->actingAs($hostManager, 'sanctum')->postJson("/api/v1/matches/{$matchId}/result", [
            'inviting_team_score' => 2,
            'invited_team_score' => 1,
            'goals' => [
                ['team_id' => $hostTeamId, 'player_user_id' => $hostManager->id, 'goals_count' => 2],
            ],
        ])->assertOk();

        $this->actingAs($guestManager, 'sanctum')->postJson("/api/v1/matches/{$matchId}/result/confirm")
            ->assertOk()
            ->assertJsonPath('data.status', 'realized')
            ->assertJsonPath('data.result.status', 'confirmed');

        $this->actingAs($hostManager, 'sanctum')->getJson("/api/v1/teams/{$hostTeamId}/matches")
            ->assertOk()
            ->assertJsonPath('data.summary.wins', 1)
            ->assertJsonPath('data.summary.losses', 0);

        $this->actingAs($hostManager, 'sanctum')->getJson("/api/v1/players/{$hostManager->id}")
            ->assertOk()
            ->assertJsonPath('data.statistics.matches', 1)
            ->assertJsonPath('data.statistics.goals', 2);
    }
}

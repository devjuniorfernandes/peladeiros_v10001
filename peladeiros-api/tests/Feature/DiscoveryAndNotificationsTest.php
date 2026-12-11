<?php

namespace Tests\Feature;

use App\Contracts\PushNotificationDispatcherInterface;
use App\Models\DeviceToken;
use App\Models\Municipality;
use App\Models\Province;
use App\Models\User;
use App\Services\NotificationService;
use Database\Seeders\AngolaLocationsSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class DiscoveryAndNotificationsTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(AngolaLocationsSeeder::class);
    }

    public function test_discovery_prioritizes_user_location_and_filters_correctly(): void
    {
        $luanda = Province::query()->where('code', 'LUA')->firstOrFail();
        $talatona = Municipality::query()->where('province_id', $luanda->id)->where('name', 'Talatona')->firstOrFail();
        $benguela = Province::query()->where('code', 'BGU')->firstOrFail();
        $lobito = Municipality::query()->where('province_id', $benguela->id)->where('name', 'Lobito')->firstOrFail();

        $luandaUser = User::query()->create(['firebase_uid' => 'u_lua', 'phone_e164' => '+244923200001']);
        $benguelaUser = User::query()->create(['firebase_uid' => 'u_bgu', 'phone_e164' => '+244923200002']);

        $this->actingAs($luandaUser, 'sanctum')->postJson('/api/v1/profile/player', [
            'full_name' => 'Jogador Luanda',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'position' => 'midfielder',
        ])->assertCreated();

        $this->actingAs($benguelaUser, 'sanctum')->postJson('/api/v1/profile/player', [
            'full_name' => 'Jogador Benguela',
            'province_id' => $benguela->id,
            'municipality_id' => $lobito->id,
            'position' => 'goalkeeper',
        ])->assertCreated();

        $this->actingAs($benguelaUser, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Lobito Stars',
            'province_id' => $benguela->id,
            'municipality_id' => $lobito->id,
            'description' => 'Equipa de Benguela.',
        ])->assertCreated();

        $this->actingAs($luandaUser, 'sanctum')->postJson('/api/v1/teams', [
            'name' => 'Talatona FC',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa de Luanda.',
        ])->assertCreated();

        // Luanda user sees Luanda team first
        $this->actingAs($luandaUser, 'sanctum')
            ->getJson('/api/v1/discovery/teams')
            ->assertOk()
            ->assertJsonPath('data.0.name', 'Talatona FC');

        // Filter players by position
        $this->actingAs($luandaUser, 'sanctum')
            ->getJson('/api/v1/discovery/players?position=goalkeeper')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.full_name', 'Jogador Benguela');
    }

    public function test_fcm_notification_dispatches_and_prunes_invalid_tokens(): void
    {
        $this->app->bind(PushNotificationDispatcherInterface::class, fn () => new class implements PushNotificationDispatcherInterface
        {
            public function sendToTokens(array $tokens, string $title, string $body, array $data = []): array
            {
                return ['stale_token_123'];
            }
        });

        $user = User::query()->create(['firebase_uid' => 'u_notif', 'phone_e164' => '+244923300001']);

        $this->actingAs($user, 'sanctum')->postJson('/api/v1/devices/fcm-token', [
            'fcm_token' => 'valid_token_abc',
            'platform' => 'ios',
        ])->assertOk();

        $this->actingAs($user, 'sanctum')->postJson('/api/v1/devices/fcm-token', [
            'fcm_token' => 'stale_token_123',
            'platform' => 'android',
        ])->assertOk();

        app(NotificationService::class)->notifyUser(
            userId: $user->id,
            type: 'match_reminder',
            title: 'Lembrete de partida!',
            body: 'O teu jogo começa hoje às 20h00.',
            data: ['route' => '/matches/1'],
        );

        // Invalid token pruned, valid token retained
        $this->assertDatabaseMissing('device_tokens', ['fcm_token' => 'stale_token_123']);
        $this->assertDatabaseHas('device_tokens', ['fcm_token' => 'valid_token_abc']);
        $this->assertSame(1, DeviceToken::query()->count());

        $list = $this->actingAs($user, 'sanctum')->getJson('/api/v1/notifications')
            ->assertOk()
            ->assertJsonPath('meta.unread_count', 1);

        $notifId = $list->json('data.0.id');

        $this->actingAs($user, 'sanctum')
            ->patchJson("/api/v1/notifications/{$notifId}/read")
            ->assertOk();

        $this->actingAs($user, 'sanctum')
            ->getJson('/api/v1/notifications')
            ->assertJsonPath('meta.unread_count', 0);
    }
}

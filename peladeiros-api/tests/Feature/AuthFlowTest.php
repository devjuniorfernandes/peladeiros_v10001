<?php

namespace Tests\Feature;

use App\Contracts\FirebaseTokenVerifierInterface;
use App\Data\VerifiedFirebaseIdentity;
use App\Models\DeviceToken;
use App\Models\User;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AuthFlowTest extends TestCase
{
    use RefreshDatabase;

    public function test_email_register_login_and_logout_flow(): void
    {
        $register = $this->postJson('/api/v1/auth/register', [
            'email' => 'Junior@Peladeiros.ao',
            'password' => 'segredo123',
            'device_name' => 'iPhone 15',
            'platform' => 'ios',
            'fcm_token' => 'fcm_email_001',
        ]);

        $register->assertCreated()
            ->assertJsonPath('data.is_new_user', true)
            ->assertJsonPath('data.onboarding_completed', false)
            ->assertJsonPath('data.user.email', 'junior@peladeiros.ao');

        // Duplicate email rejected (422)
        $this->postJson('/api/v1/auth/register', [
            'email' => 'junior@peladeiros.ao',
            'password' => 'segredo123',
        ])->assertStatus(422);

        // Wrong password rejected (401)
        $this->postJson('/api/v1/auth/login', [
            'email' => 'junior@peladeiros.ao',
            'password' => 'errada999',
        ])->assertUnauthorized();

        // Valid login succeeds
        $login = $this->postJson('/api/v1/auth/login', [
            'email' => 'junior@peladeiros.ao',
            'password' => 'segredo123',
        ]);

        $login->assertOk()
            ->assertJsonPath('data.is_new_user', false)
            ->assertJsonPath('data.user.email', 'junior@peladeiros.ao');

        $token = $login->json('data.token');
        $this->withToken($token)
            ->getJson('/api/v1/auth/me')
            ->assertOk()
            ->assertJsonPath('data.email', 'junior@peladeiros.ao');

        $this->withToken($token)
            ->postJson('/api/v1/auth/logout', ['fcm_token' => 'fcm_email_001'])
            ->assertNoContent();

        $this->assertSame(0, DeviceToken::query()->count());
    }

    public function test_phone_auth_is_inactive_by_default(): void
    {
        config()->set('firebase.phone_auth_enabled', false);

        $this->postJson('/api/v1/auth/firebase', [
            'firebase_id_token' => str_repeat('a', 40),
        ])->assertStatus(503)
            ->assertJsonPath('error_code', 'PHONE_AUTH_DISABLED');
    }

    public function test_firebase_phone_auth_works_when_enabled(): void
    {
        config()->set('firebase.phone_auth_enabled', true);

        $this->app->bind(FirebaseTokenVerifierInterface::class, fn () => new class implements FirebaseTokenVerifierInterface
        {
            public function verify(string $idToken): VerifiedFirebaseIdentity
            {
                return new VerifiedFirebaseIdentity('fb_uid_001', '923 456 789');
            }
        });

        $response = $this->postJson('/api/v1/auth/firebase', [
            'firebase_id_token' => str_repeat('a', 40),
            'device_name' => 'Pixel 9',
            'platform' => 'android',
            'fcm_token' => 'fcm_token_android_001',
        ]);

        $response->assertOk()
            ->assertJsonPath('data.is_new_user', true)
            ->assertJsonPath('data.user.phone_e164', '+244923456789');

        $this->assertSame(1, User::query()->count());
    }

    public function test_invalid_firebase_token_returns_401_when_enabled(): void
    {
        config()->set('firebase.phone_auth_enabled', true);

        $this->app->bind(FirebaseTokenVerifierInterface::class, fn () => new class implements FirebaseTokenVerifierInterface
        {
            public function verify(string $idToken): VerifiedFirebaseIdentity
            {
                throw new AuthenticationException('Token inválido.');
            }
        });

        $this->postJson('/api/v1/auth/firebase', [
            'firebase_id_token' => str_repeat('x', 40),
        ])->assertUnauthorized();
    }

    public function test_authenticated_user_can_update_password_and_request_reset(): void
    {
        $user = User::query()->create([
            'email' => 'jogador.senha@peladeiros.ao',
            'password' => 'antiga123',
        ]);

        // Wrong current password rejected
        $this->actingAs($user, 'sanctum')->patchJson('/api/v1/auth/password', [
            'current_password' => 'errada123',
            'password' => 'nova1234',
            'password_confirmation' => 'nova1234',
        ])->assertUnprocessable();

        // Valid password update succeeds
        $this->actingAs($user, 'sanctum')->patchJson('/api/v1/auth/password', [
            'current_password' => 'antiga123',
            'password' => 'nova1234',
            'password_confirmation' => 'nova1234',
        ])->assertOk();

        // Can login with new password
        $this->postJson('/api/v1/auth/login', [
            'email' => 'jogador.senha@peladeiros.ao',
            'password' => 'nova1234',
        ])->assertOk();

        // Forgot password returns 200 safely
        $this->postJson('/api/v1/auth/forgot-password', [
            'email' => 'jogador.senha@peladeiros.ao',
        ])->assertOk();
    }
}

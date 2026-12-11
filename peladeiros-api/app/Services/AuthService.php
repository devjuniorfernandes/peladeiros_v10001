<?php

namespace App\Services;

use App\Contracts\FirebaseTokenVerifierInterface;
use App\Models\DeviceToken;
use App\Models\GameMatch;
use App\Models\MatchAttendance;
use App\Models\MatchOpenParticipant;
use App\Models\Team;
use App\Models\TeamMembershipRequest;
use App\Models\User;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class AuthService
{
    public function __construct(
        private readonly FirebaseTokenVerifierInterface $tokenVerifier,
        private readonly PhoneNumberNormalizer $phoneNormalizer,
    ) {}

    /**
     * @return array{token: string, is_new_user: bool, onboarding_completed: bool, user: User}
     */
    public function registerWithEmail(
        string $email,
        string $password,
        ?string $deviceName = null,
        ?string $platform = null,
        ?string $fcmToken = null,
    ): array {
        $normalizedEmail = mb_strtolower(trim($email));

        return DB::transaction(function () use ($normalizedEmail, $password, $deviceName, $platform, $fcmToken): array {
            $user = User::query()->create([
                'email' => $normalizedEmail,
                'password' => $password,
                'status' => 'active',
                'last_login_at' => now(),
            ]);

            $this->upsertDeviceToken($user, $deviceName, $platform, $fcmToken);

            return $this->issueSessionPayload($user, isNewUser: true, deviceName: $deviceName, platform: $platform);
        });
    }

    /**
     * @return array{token: string, is_new_user: bool, onboarding_completed: bool, user: User}
     */
    public function loginWithEmail(
        string $email,
        string $password,
        ?string $deviceName = null,
        ?string $platform = null,
        ?string $fcmToken = null,
    ): array {
        $normalizedEmail = mb_strtolower(trim($email));

        $user = User::withTrashed()
            ->where('email', $normalizedEmail)
            ->first();

        if (! $user || ! $user->password || ! Hash::check($password, $user->password)) {
            throw new AuthenticationException('Email ou palavra-passe incorrectos.');
        }

        if ($user->trashed() || $user->status === 'suspended') {
            throw new AuthenticationException('Esta conta encontra-se suspensa ou desactivada.');
        }

        return DB::transaction(function () use ($user, $deviceName, $platform, $fcmToken): array {
            $user->forceFill(['last_login_at' => now()])->save();
            $this->upsertDeviceToken($user, $deviceName, $platform, $fcmToken);

            return $this->issueSessionPayload($user, isNewUser: false, deviceName: $deviceName, platform: $platform);
        });
    }

    /**
     * Kept ready for future Phone Auth reactivation (controlled by config('firebase.phone_auth_enabled')).
     *
     * @return array{token: string, is_new_user: bool, onboarding_completed: bool, user: User}
     */
    public function authenticateWithFirebase(
        string $firebaseIdToken,
        ?string $deviceName = null,
        ?string $platform = null,
        ?string $fcmToken = null,
    ): array {
        $identity = $this->tokenVerifier->verify($firebaseIdToken);
        $normalizedPhone = $this->phoneNormalizer->normalizeE164($identity->phoneNumber);

        return DB::transaction(function () use ($identity, $normalizedPhone, $deviceName, $platform, $fcmToken): array {
            $user = User::withTrashed()
                ->where('firebase_uid', $identity->firebaseUid)
                ->orWhere('phone_e164', $normalizedPhone)
                ->first();

            $isNewUser = false;

            if (! $user) {
                $user = User::query()->create([
                    'firebase_uid' => $identity->firebaseUid,
                    'phone_e164' => $normalizedPhone,
                    'status' => 'active',
                    'last_login_at' => now(),
                ]);
                $isNewUser = true;
            } else {
                if ($user->trashed() || $user->status === 'suspended') {
                    throw new AuthenticationException('Esta conta encontra-se suspensa ou desactivada.');
                }

                $user->forceFill([
                    'firebase_uid' => $identity->firebaseUid,
                    'phone_e164' => $normalizedPhone,
                    'last_login_at' => now(),
                ])->save();
            }

            $this->upsertDeviceToken($user, $deviceName, $platform, $fcmToken);

            return $this->issueSessionPayload($user, isNewUser: $isNewUser, deviceName: $deviceName, platform: $platform);
        });
    }

    public function logout(User $user, ?string $fcmToken = null): void
    {
        if ($fcmToken) {
            DeviceToken::query()
                ->where('user_id', $user->id)
                ->where('fcm_token', $fcmToken)
                ->delete();
        }

        $user->currentAccessToken()?->delete();
    }

    public function deactivateAccount(User $user): void
    {
        DB::transaction(function () use ($user): void {
            $affectedTeamIds = $user->activeMemberships()->pluck('team_id')->unique()->all();

            // Remove user from all teams cleanly so no ghost memberships remain
            $user->activeMemberships()->update([
                'status' => 'removed',
                'ended_at' => now(),
            ]);

            // Cancel pending membership requests involving this user
            TeamMembershipRequest::query()
                ->where('player_user_id', $user->id)
                ->where('status', 'pending')
                ->update([
                    'status' => 'cancelled',
                    'responded_at' => now(),
                ]);

            MatchOpenParticipant::query()->where('user_id', $user->id)->delete();
            MatchAttendance::query()->where('user_id', $user->id)->delete();

            // Update each affected team; deactivate any team left with 0 active administrators
            foreach ($affectedTeamIds as $teamId) {
                $team = Team::query()->find($teamId);
                if (! $team) {
                    continue;
                }

                $activeCount = $team->activeMemberships()
                    ->whereHas('user', fn ($u) => $u->where('status', 'active'))
                    ->count();
                $team->forceFill(['active_players_count' => $activeCount])->save();

                $hasActiveAdmin = $team->activeManagers()
                    ->whereHas('user', fn ($u) => $u->where('status', 'active'))
                    ->exists();

                if (! $hasActiveAdmin) {
                    GameMatch::query()
                        ->where('status', 'proposed')
                        ->where(function ($q) use ($team) {
                            $q->where('inviting_team_id', $team->id)
                                ->orWhere('invited_team_id', $team->id);
                        })
                        ->update([
                            'status' => 'cancelled',
                            'cancellation_reason' => 'Equipa desactivada por falta de administrador.',
                            'cancelled_at' => now(),
                        ]);
                    $team->delete();
                }
            }

            $user->deviceTokens()->delete();
            $user->tokens()->delete();
            $user->forceFill(['status' => 'deleted'])->save();
            $user->delete();
        });
    }

    private function upsertDeviceToken(User $user, ?string $deviceName, ?string $platform, ?string $fcmToken): void
    {
        if (! $fcmToken || ! $platform) {
            return;
        }

        DeviceToken::query()->updateOrCreate(
            ['fcm_token' => $fcmToken],
            [
                'user_id' => $user->id,
                'platform' => $platform,
                'device_name' => $deviceName,
                'last_seen_at' => now(),
            ]
        );
    }

    /**
     * @return array{token: string, is_new_user: bool, onboarding_completed: bool, user: User}
     */
    private function issueSessionPayload(User $user, bool $isNewUser, ?string $deviceName, ?string $platform): array
    {
        $tokenName = $deviceName ?: ($platform ?: 'mobile-app');
        $expirationMinutes = (int) config('sanctum.expiration', 43200);
        $expiresAt = $expirationMinutes > 0 ? now()->addMinutes($expirationMinutes) : null;

        $plainTextToken = $user->createToken($tokenName, ['*'], $expiresAt)->plainTextToken;
        $user->load(['playerProfile.province', 'playerProfile.municipality']);

        return [
            'token' => $plainTextToken,
            'is_new_user' => $isNewUser,
            'onboarding_completed' => $user->onboarding_completed_at !== null,
            'user' => $user,
        ];
    }
}

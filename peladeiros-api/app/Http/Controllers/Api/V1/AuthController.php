<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Auth\FirebaseAuthRequest;
use App\Http\Requests\Api\V1\Auth\LoginEmailRequest;
use App\Http\Requests\Api\V1\Auth\RegisterEmailRequest;
use App\Http\Resources\Api\V1\PlayerProfileResource;
use App\Models\TeamMembershipRequest;
use App\Models\User;
use App\Services\AuthService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Password;

class AuthController extends Controller
{
    public function __construct(
        private readonly AuthService $authService,
    ) {}

    public function register(RegisterEmailRequest $request): JsonResponse
    {
        $result = $this->authService->registerWithEmail(
            email: (string) $request->validated('email'),
            password: (string) $request->validated('password'),
            deviceName: $request->validated('device_name'),
            platform: $request->validated('platform'),
            fcmToken: $request->validated('fcm_token'),
        );

        return $this->authResponse($result, 'Conta criada com sucesso.', 201);
    }

    public function login(LoginEmailRequest $request): JsonResponse
    {
        $result = $this->authService->loginWithEmail(
            email: (string) $request->validated('email'),
            password: (string) $request->validated('password'),
            deviceName: $request->validated('device_name'),
            platform: $request->validated('platform'),
            fcmToken: $request->validated('fcm_token'),
        );

        return $this->authResponse($result, 'Sessão iniciada com sucesso.');
    }

    public function firebase(FirebaseAuthRequest $request): JsonResponse
    {
        if (! config('firebase.phone_auth_enabled')) {
            return response()->json([
                'message' => 'A autenticação por telefone (SMS) está temporariamente inactiva. Utiliza email e palavra-passe.',
                'error_code' => 'PHONE_AUTH_DISABLED',
            ], 503);
        }

        $result = $this->authService->authenticateWithFirebase(
            firebaseIdToken: (string) $request->validated('firebase_id_token'),
            deviceName: $request->validated('device_name'),
            platform: $request->validated('platform'),
            fcmToken: $request->validated('fcm_token'),
        );

        return $this->authResponse($result, 'Autenticação realizada com sucesso.');
    }

    public function me(Request $request): JsonResponse
    {
        $user = $request->user()->load([
            'playerProfile.province',
            'playerProfile.municipality',
        ]);

        $pendingInvitations = TeamMembershipRequest::query()
            ->where('player_user_id', $user->id)
            ->where('direction', 'team_to_player')
            ->where('status', 'pending')
            ->count();

        $unreadNotifications = $user->appNotifications()
            ->whereNull('read_at')
            ->count();

        return response()->json([
            'data' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'phone_e164' => $user->phone_e164,
                'onboarding_completed' => $user->onboarding_completed_at !== null,
                'has_player_profile' => $user->playerProfile !== null,
                'managed_teams_count' => $user->managedTeams()->count(),
                'pending_invitations_count' => $pendingInvitations,
                'unread_notifications_count' => $unreadNotifications,
                'player_profile' => $user->playerProfile
                    ? new PlayerProfileResource($user->playerProfile)
                    : null,
            ],
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'fcm_token' => ['nullable', 'string', 'max:512'],
        ]);

        $this->authService->logout($request->user(), $validated['fcm_token'] ?? null);

        return response()->json(null, 204);
    }

    public function updatePassword(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'current_password' => ['required', 'string'],
            'password' => ['required', 'string', 'min:6', 'max:128', 'confirmed'],
        ]);

        $user = $request->user();
        if (! $user->password || ! Hash::check($validated['current_password'], $user->password)) {
            return response()->json([
                'message' => 'A palavra-passe actual está incorrecta.',
                'error_code' => 'INVALID_CURRENT_PASSWORD',
            ], 422);
        }

        $user->forceFill(['password' => $validated['password']])->save();

        return response()->json([
            'message' => 'Palavra-passe actualizada com sucesso.',
        ]);
    }

    public function forgotPassword(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => ['required', 'email:rfc'],
        ]);

        try {
            Password::sendResetLink(['email' => mb_strtolower(trim($validated['email']))]);
        } catch (\Throwable) {
            // Never leak account existence or break if SMTP is not configured locally
        }

        return response()->json([
            'message' => 'Se existir uma conta com este email, enviámos instruções de recuperação da palavra-passe.',
        ]);
    }

    public function destroyAccount(Request $request): JsonResponse
    {
        $this->authService->deactivateAccount($request->user());

        return response()->json(null, 204);
    }

    /**
     * @param  array{token: string, is_new_user: bool, onboarding_completed: bool, user: User}  $result
     */
    private function authResponse(array $result, string $message, int $status = 200): JsonResponse
    {
        $user = $result['user'];

        return response()->json([
            'data' => [
                'token' => $result['token'],
                'token_type' => 'Bearer',
                'is_new_user' => $result['is_new_user'],
                'onboarding_completed' => $result['onboarding_completed'],
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone_e164' => $user->phone_e164,
                    'has_player_profile' => $user->playerProfile !== null,
                    'managed_teams_count' => $user->managedTeams()->count(),
                    'player_profile' => $user->playerProfile
                        ? new PlayerProfileResource($user->playerProfile)
                        : null,
                ],
            ],
            'message' => $message,
        ], $status);
    }
}

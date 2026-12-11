<?php

namespace App\Services\Firebase;

use App\Contracts\FirebaseTokenVerifierInterface;
use App\Data\VerifiedFirebaseIdentity;
use Illuminate\Auth\AuthenticationException;
use Kreait\Firebase\Factory;
use Throwable;

class KreaitFirebaseTokenVerifier implements FirebaseTokenVerifierInterface
{
    public function verify(string $idToken): VerifiedFirebaseIdentity
    {
        $credentialsPath = config('firebase.credentials');

        if (! $credentialsPath || ! is_file($credentialsPath)) {
            throw new AuthenticationException('Serviço de autenticação Firebase não configurado no servidor.');
        }

        try {
            $auth = (new Factory)
                ->withServiceAccount($credentialsPath)
                ->createAuth();

            $verifiedToken = $auth->verifyIdToken($idToken, checkIfRevoked: true);
            $claims = $verifiedToken->claims();

            $uid = (string) $claims->get('sub');
            $phone = (string) ($claims->get('phone_number') ?? '');

            if ($uid === '' || $phone === '') {
                throw new AuthenticationException('Token Firebase inválido: número de telefone ausente.');
            }

            return new VerifiedFirebaseIdentity(
                firebaseUid: $uid,
                phoneNumber: $phone,
            );
        } catch (AuthenticationException $e) {
            throw $e;
        } catch (Throwable) {
            throw new AuthenticationException('Token de autenticação Firebase inválido ou expirado.');
        }
    }
}

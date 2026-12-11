<?php

namespace App\Contracts;

use App\Data\VerifiedFirebaseIdentity;
use Illuminate\Auth\AuthenticationException;

interface FirebaseTokenVerifierInterface
{
    /**
     * Verifies a Firebase ID Token and returns the verified identity.
     *
     * @throws AuthenticationException
     */
    public function verify(string $idToken): VerifiedFirebaseIdentity;
}

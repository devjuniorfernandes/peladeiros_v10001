<?php

namespace App\Data;

readonly class VerifiedFirebaseIdentity
{
    public function __construct(
        public string $firebaseUid,
        public string $phoneNumber,
    ) {}
}

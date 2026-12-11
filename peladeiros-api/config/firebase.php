<?php

$credentials = env('FIREBASE_CREDENTIALS');

if (is_string($credentials) && $credentials !== '' && ! str_starts_with($credentials, '/')) {
    $credentials = base_path($credentials);
}

return [
    'project_id' => env('FIREBASE_PROJECT_ID'),
    'credentials' => $credentials,
    'fcm_enabled' => (bool) env('FIREBASE_FCM_ENABLED', false),
    'phone_auth_enabled' => (bool) env('AUTH_PHONE_ENABLED', false),
];

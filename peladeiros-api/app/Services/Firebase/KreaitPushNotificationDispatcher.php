<?php

namespace App\Services\Firebase;

use App\Contracts\PushNotificationDispatcherInterface;
use Illuminate\Support\Facades\Log;
use Kreait\Firebase\Factory;
use Kreait\Firebase\Messaging\CloudMessage;
use Kreait\Firebase\Messaging\Notification;
use Throwable;

class KreaitPushNotificationDispatcher implements PushNotificationDispatcherInterface
{
    public function sendToTokens(array $tokens, string $title, string $body, array $data = []): array
    {
        if (empty($tokens) || ! config('firebase.fcm_enabled')) {
            return [];
        }

        $credentialsPath = config('firebase.credentials');
        if (! $credentialsPath || ! is_file($credentialsPath)) {
            Log::warning('FCM skipped: Firebase credentials file not configured.');

            return [];
        }

        try {
            $messaging = (new Factory)
                ->withServiceAccount($credentialsPath)
                ->createMessaging();

            $stringData = array_map(static fn ($value) => (string) $value, $data);

            $message = CloudMessage::new()
                ->withNotification(Notification::create($title, $body))
                ->withData($stringData);

            $report = $messaging->sendMulticast($message, $tokens);

            return array_values(array_unique(array_merge(
                $report->unknownTokens(),
                $report->invalidTokens(),
            )));
        } catch (Throwable $e) {
            Log::error('FCM dispatch failed', ['error' => $e->getMessage()]);

            return [];
        }
    }
}

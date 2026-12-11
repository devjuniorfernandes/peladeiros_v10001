<?php

namespace App\Jobs;

use App\Contracts\PushNotificationDispatcherInterface;
use App\Models\AppNotification;
use App\Models\DeviceToken;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class SendFcmNotificationJob implements ShouldQueue
{
    use Queueable;

    public int $tries = 3;

    public function __construct(
        public readonly string $notificationId,
    ) {}

    public function handle(PushNotificationDispatcherInterface $dispatcher): void
    {
        $notification = AppNotification::query()->find($this->notificationId);
        if (! $notification) {
            return;
        }

        $tokens = DeviceToken::query()
            ->where('user_id', $notification->user_id)
            ->pluck('fcm_token')
            ->all();

        if (empty($tokens)) {
            return;
        }

        $payload = array_merge($notification->data ?? [], [
            'notification_id' => $notification->id,
            'type' => $notification->type,
        ]);

        $invalidTokens = $dispatcher->sendToTokens(
            tokens: $tokens,
            title: $notification->title,
            body: $notification->body,
            data: $payload,
        );

        if (! empty($invalidTokens)) {
            DeviceToken::query()->whereIn('fcm_token', $invalidTokens)->delete();
        }

        $notification->forceFill(['sent_via_fcm_at' => now()])->save();
    }
}

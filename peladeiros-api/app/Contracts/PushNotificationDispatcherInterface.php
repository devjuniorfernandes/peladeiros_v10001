<?php

namespace App\Contracts;

interface PushNotificationDispatcherInterface
{
    /**
     * Sends a multicast push notification and returns invalid/unregistered tokens to prune.
     *
     * @param  array<int, string>  $tokens
     * @param  array<string, string>  $data
     * @return array<int, string> Invalid FCM tokens that should be removed.
     */
    public function sendToTokens(array $tokens, string $title, string $body, array $data = []): array;
}

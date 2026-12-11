<?php

namespace App\Services;

use App\Jobs\SendFcmNotificationJob;
use App\Models\AppNotification;
use App\Models\Team;

class NotificationService
{
    /**
     * @param  array<string, mixed>  $data
     */
    public function notifyUser(int $userId, string $type, string $title, string $body, array $data = []): AppNotification
    {
        $notification = AppNotification::query()->create([
            'user_id' => $userId,
            'type' => $type,
            'title' => $title,
            'body' => $body,
            'data' => $data,
        ]);

        SendFcmNotificationJob::dispatch($notification->id);

        return $notification;
    }

    /**
     * @param  array<string, mixed>  $data
     */
    public function notifyTeamManagers(Team|int $team, string $type, string $title, string $body, array $data = [], ?int $excludeUserId = null): void
    {
        $teamModel = $team instanceof Team ? $team : Team::query()->find($team);
        if (! $teamModel) {
            return;
        }

        $managerIds = $teamModel->activeManagers()
            ->when($excludeUserId !== null, fn ($q) => $q->where('user_id', '!=', $excludeUserId))
            ->pluck('user_id')
            ->unique()
            ->all();

        foreach ($managerIds as $managerId) {
            $this->notifyUser((int) $managerId, $type, $title, $body, $data);
        }
    }

    /**
     * @param  array<string, mixed>  $data
     */
    public function notifyTeamMembers(Team|int $team, string $type, string $title, string $body, array $data = [], ?int $excludeUserId = null): void
    {
        $teamModel = $team instanceof Team ? $team : Team::query()->find($team);
        if (! $teamModel) {
            return;
        }

        $memberIds = $teamModel->activeMemberships()
            ->when($excludeUserId !== null, fn ($q) => $q->where('user_id', '!=', $excludeUserId))
            ->pluck('user_id')
            ->unique()
            ->all();

        foreach ($memberIds as $memberId) {
            $this->notifyUser((int) $memberId, $type, $title, $body, $data);
        }
    }
}

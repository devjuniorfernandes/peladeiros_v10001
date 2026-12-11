<?php

namespace App\Console\Commands;

use App\Models\GameMatch;
use App\Services\NotificationService;
use Illuminate\Console\Command;

class SendMatchRemindersCommand extends Command
{
    protected $signature = 'peladeiros:send-match-reminders';

    protected $description = 'Envia lembretes push FCM para partidas confirmadas nas próximas 24 horas.';

    public function handle(NotificationService $notificationService): int
    {
        $matches = GameMatch::query()
            ->with(['invitingTeam', 'invitedTeam'])
            ->where('status', 'confirmed')
            ->whereNull('reminder_sent_at')
            ->whereBetween('scheduled_at', [now(), now()->addHours(24)])
            ->get();

        foreach ($matches as $match) {
            $timeLabel = $match->scheduled_at->format('d/m • H\\hi');
            foreach ([$match->invitingTeam, $match->invitedTeam] as $team) {
                $notificationService->notifyTeamMembers(
                    team: $team,
                    type: 'match_reminder',
                    title: 'Lembrete de partida!',
                    body: "{$match->invitingTeam->name} vs {$match->invitedTeam->name} em {$match->field_name} ({$timeLabel}).",
                    data: [
                        'entity_type' => 'match',
                        'entity_id' => (string) $match->id,
                        'route' => "/matches/{$match->id}",
                    ],
                );
            }

            $match->forceFill(['reminder_sent_at' => now()])->save();
        }

        $this->info("Lembretes processados: {$matches->count()}");

        return self::SUCCESS;
    }
}

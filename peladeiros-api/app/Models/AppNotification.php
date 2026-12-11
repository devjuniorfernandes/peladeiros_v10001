<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class AppNotification extends Model
{
    use HasUuids;

    protected $table = 'notifications';

    public const TYPES = [
        'team_invitation_received',
        'membership_request_received',
        'membership_accepted',
        'membership_rejected',
        'match_invitation_received',
        'match_invitation_accepted',
        'match_invitation_rejected',
        'match_reminder',
        'match_result_submitted',
        'match_result_confirmed',
        'match_result_contested',
    ];

    protected $fillable = [
        'user_id',
        'type',
        'title',
        'body',
        'data',
        'read_at',
        'sent_via_fcm_at',
    ];

    protected function casts(): array
    {
        return [
            'data' => 'array',
            'read_at' => 'datetime',
            'sent_via_fcm_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}

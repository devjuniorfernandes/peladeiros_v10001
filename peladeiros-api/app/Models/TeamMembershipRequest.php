<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TeamMembershipRequest extends Model
{
    public const DIRECTIONS = ['player_to_team', 'team_to_player'];

    public const STATUSES = ['pending', 'accepted', 'rejected', 'cancelled'];

    protected $fillable = [
        'team_id',
        'player_user_id',
        'initiated_by_user_id',
        'direction',
        'status',
        'message',
        'responded_by_user_id',
        'responded_at',
    ];

    protected function casts(): array
    {
        return [
            'responded_at' => 'datetime',
        ];
    }

    public function team(): BelongsTo
    {
        return $this->belongsTo(Team::class);
    }

    public function player(): BelongsTo
    {
        return $this->belongsTo(User::class, 'player_user_id');
    }

    public function initiator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'initiated_by_user_id');
    }

    public function responder(): BelongsTo
    {
        return $this->belongsTo(User::class, 'responded_by_user_id');
    }
}

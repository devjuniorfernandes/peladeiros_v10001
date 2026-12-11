<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class MatchResult extends Model
{
    public const STATUSES = ['submitted', 'confirmed', 'contested'];

    protected $fillable = [
        'match_id',
        'inviting_team_score',
        'invited_team_score',
        'submitted_by_team_id',
        'submitted_by_user_id',
        'status',
        'confirmed_by_user_id',
        'confirmed_at',
        'contested_by_user_id',
        'contested_reason',
        'contested_at',
        'stats_applied_at',
    ];

    protected function casts(): array
    {
        return [
            'inviting_team_score' => 'integer',
            'invited_team_score' => 'integer',
            'confirmed_at' => 'datetime',
            'contested_at' => 'datetime',
            'stats_applied_at' => 'datetime',
        ];
    }

    public function match(): BelongsTo
    {
        return $this->belongsTo(GameMatch::class, 'match_id');
    }

    public function submittedByTeam(): BelongsTo
    {
        return $this->belongsTo(Team::class, 'submitted_by_team_id');
    }
}

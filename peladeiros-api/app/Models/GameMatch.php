<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class GameMatch extends Model
{
    protected $table = 'matches';

    public const STATUSES = ['proposed', 'confirmed', 'realized', 'cancelled'];

    protected $fillable = [
        'inviting_team_id',
        'invited_team_id',
        'created_by_user_id',
        'field_id',
        'field_name',
        'match_date',
        'match_time',
        'scheduled_at',
        'alternative_days',
        'observations',
        'is_open_for_players',
        'open_slots_limit',
        'status',
        'cancellation_reason',
        'cancelled_by_user_id',
        'confirmed_at',
        'realized_at',
        'cancelled_at',
        'reminder_sent_at',
    ];

    protected function casts(): array
    {
        return [
            'match_date' => 'date:Y-m-d',
            'scheduled_at' => 'datetime',
            'alternative_days' => 'array',
            'is_open_for_players' => 'boolean',
            'open_slots_limit' => 'integer',
            'confirmed_at' => 'datetime',
            'realized_at' => 'datetime',
            'cancelled_at' => 'datetime',
            'reminder_sent_at' => 'datetime',
        ];
    }

    public function invitingTeam(): BelongsTo
    {
        return $this->belongsTo(Team::class, 'inviting_team_id');
    }

    public function invitedTeam(): BelongsTo
    {
        return $this->belongsTo(Team::class, 'invited_team_id');
    }

    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by_user_id');
    }

    public function field(): BelongsTo
    {
        return $this->belongsTo(Field::class);
    }

    public function result(): HasOne
    {
        return $this->hasOne(MatchResult::class, 'match_id');
    }

    public function goals(): HasMany
    {
        return $this->hasMany(MatchGoal::class, 'match_id');
    }

    public function statusLogs(): HasMany
    {
        return $this->hasMany(MatchStatusLog::class, 'match_id')->orderBy('created_at');
    }

    public function openParticipants(): HasMany
    {
        return $this->hasMany(MatchOpenParticipant::class, 'match_id')->orderBy('joined_at');
    }

    public function attendances(): HasMany
    {
        return $this->hasMany(MatchAttendance::class, 'match_id')->orderByDesc('responded_at');
    }

    public function teamRatings(): HasMany
    {
        return $this->hasMany(MatchTeamRating::class, 'match_id')->orderByDesc('created_at');
    }
}

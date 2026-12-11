<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Team extends Model
{
    use SoftDeletes;

    public const DAYS = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

    protected $fillable = [
        'created_by_user_id',
        'name',
        'slug',
        'emblem_path',
        'cover_path',
        'province_id',
        'municipality_id',
        'description',
        'favorite_field_id',
        'favorite_field_custom',
        'available_days',
        'is_accepting_players',
        'is_official',
        'matches_count',
        'active_players_count',
        'wins_count',
        'draws_count',
        'losses_count',
    ];

    protected function casts(): array
    {
        return [
            'available_days' => 'array',
            'is_accepting_players' => 'boolean',
            'is_official' => 'boolean',
            'matches_count' => 'integer',
            'active_players_count' => 'integer',
            'wins_count' => 'integer',
            'draws_count' => 'integer',
            'losses_count' => 'integer',
        ];
    }

    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by_user_id');
    }

    public function province(): BelongsTo
    {
        return $this->belongsTo(Province::class);
    }

    public function municipality(): BelongsTo
    {
        return $this->belongsTo(Municipality::class);
    }

    public function favoriteField(): BelongsTo
    {
        return $this->belongsTo(Field::class, 'favorite_field_id');
    }

    public function memberships(): HasMany
    {
        return $this->hasMany(TeamMembership::class);
    }

    public function activeMemberships(): HasMany
    {
        return $this->hasMany(TeamMembership::class)->where('status', 'active');
    }

    public function activeManagers(): HasMany
    {
        return $this->activeMemberships()->where('role', 'manager');
    }

    public function membershipRequests(): HasMany
    {
        return $this->hasMany(TeamMembershipRequest::class);
    }

    public function homeMatches(): HasMany
    {
        return $this->hasMany(GameMatch::class, 'inviting_team_id');
    }

    public function awayMatches(): HasMany
    {
        return $this->hasMany(GameMatch::class, 'invited_team_id');
    }

    public function receivedRatings(): HasMany
    {
        return $this->hasMany(MatchTeamRating::class, 'rated_team_id');
    }

    public function reports(): HasMany
    {
        return $this->hasMany(TeamReport::class)->orderByDesc('created_at');
    }

    public function fields(): HasMany
    {
        return $this->hasMany(Field::class);
    }
}

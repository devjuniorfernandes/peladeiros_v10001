<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class MatchTeamRating extends Model
{
    protected $fillable = [
        'match_id',
        'rater_user_id',
        'rater_team_id',
        'rated_team_id',
        'rating',
        'comment',
    ];

    protected function casts(): array
    {
        return [
            'rating' => 'integer',
        ];
    }

    public function match(): BelongsTo
    {
        return $this->belongsTo(GameMatch::class, 'match_id');
    }

    public function rater(): BelongsTo
    {
        return $this->belongsTo(User::class, 'rater_user_id');
    }

    public function raterTeam(): BelongsTo
    {
        return $this->belongsTo(Team::class, 'rater_team_id');
    }

    public function ratedTeam(): BelongsTo
    {
        return $this->belongsTo(Team::class, 'rated_team_id');
    }
}

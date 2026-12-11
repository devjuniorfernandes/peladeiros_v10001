<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PlayerProfile extends Model
{
    public const POSITIONS = ['goalkeeper', 'defender', 'midfielder', 'forward'];

    protected $fillable = [
        'user_id',
        'full_name',
        'photo_path',
        'province_id',
        'municipality_id',
        'position',
        'bio',
        'matches_count',
        'goals_count',
        'active_teams_count',
    ];

    protected function casts(): array
    {
        return [
            'matches_count' => 'integer',
            'goals_count' => 'integer',
            'active_teams_count' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function province(): BelongsTo
    {
        return $this->belongsTo(Province::class);
    }

    public function municipality(): BelongsTo
    {
        return $this->belongsTo(Municipality::class);
    }
}

<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class DeletionRequest extends Model
{
    protected $fillable = [
        'target_type',
        'requester_user_id',
        'team_id',
        'reason',
        'status',
        'admin_notes',
        'reviewed_by_user_id',
        'reviewed_at',
        'due_at',
    ];

    protected function casts(): array
    {
        return [
            'reviewed_at' => 'datetime',
            'due_at' => 'datetime',
        ];
    }

    public function requester(): BelongsTo
    {
        return $this->belongsTo(User::class, 'requester_user_id')->withTrashed();
    }

    public function team(): BelongsTo
    {
        return $this->belongsTo(Team::class)->withTrashed();
    }

    public function reviewer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'reviewed_by_user_id')->withTrashed();
    }
}

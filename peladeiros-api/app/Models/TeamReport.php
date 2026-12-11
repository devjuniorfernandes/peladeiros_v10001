<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TeamReport extends Model
{
    public const REASONS = [
        'unsportsmanlike' => 'Comportamento antidesportivo',
        'fake_team' => 'Equipa falsa ou duplicada',
        'no_show' => 'Falta de comparência em jogos',
        'offensive_content' => 'Nome, imagem ou conteúdo ofensivo',
        'other' => 'Outro motivo',
    ];

    protected $fillable = [
        'team_id',
        'reporter_user_id',
        'reason',
        'description',
        'status',
        'admin_notes',
        'reviewed_by_user_id',
        'reviewed_at',
    ];

    protected function casts(): array
    {
        return [
            'reviewed_at' => 'datetime',
        ];
    }

    public function team(): BelongsTo
    {
        return $this->belongsTo(Team::class)->withTrashed();
    }

    public function reporter(): BelongsTo
    {
        return $this->belongsTo(User::class, 'reporter_user_id');
    }

    public function reviewer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'reviewed_by_user_id');
    }

    public function reasonLabel(): string
    {
        return self::REASONS[$this->reason] ?? $this->reason;
    }
}

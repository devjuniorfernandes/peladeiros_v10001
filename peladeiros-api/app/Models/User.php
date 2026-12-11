<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable, SoftDeletes;

    protected $fillable = [
        'firebase_uid',
        'phone_e164',
        'name',
        'email',
        'password',
        'onboarding_completed_at',
        'status',
        'is_admin',
        'last_login_at',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'onboarding_completed_at' => 'datetime',
            'last_login_at' => 'datetime',
            'is_admin' => 'boolean',
            'password' => 'hashed',
        ];
    }

    public function playerProfile(): HasOne
    {
        return $this->hasOne(PlayerProfile::class);
    }

    public function memberships(): HasMany
    {
        return $this->hasMany(TeamMembership::class);
    }

    public function activeMemberships(): HasMany
    {
        return $this->hasMany(TeamMembership::class)
            ->where('status', 'active')
            ->whereHas('team');
    }

    public function teams(): BelongsToMany
    {
        return $this->belongsToMany(Team::class, 'team_memberships')
            ->withPivot(['id', 'role', 'status', 'jersey_number', 'joined_at', 'ended_at'])
            ->wherePivot('status', 'active')
            ->whereNull('teams.deleted_at')
            ->whereHas('activeMemberships', function ($m) {
                $m->where('role', 'manager')
                    ->whereHas('user', fn ($u) => $u->where('status', 'active'));
            });
    }

    public function managedTeams(): BelongsToMany
    {
        return $this->teams()->wherePivot('role', 'manager');
    }

    public function deviceTokens(): HasMany
    {
        return $this->hasMany(DeviceToken::class);
    }

    public function appNotifications(): HasMany
    {
        return $this->hasMany(AppNotification::class);
    }

    public function isManagerOf(Team|int $team): bool
    {
        $teamId = $team instanceof Team ? $team->id : $team;

        return $this->activeMemberships()
            ->where('team_id', $teamId)
            ->where('role', 'manager')
            ->exists();
    }

    public function isActiveMemberOf(Team|int $team): bool
    {
        $teamId = $team instanceof Team ? $team->id : $team;

        return $this->activeMemberships()
            ->where('team_id', $teamId)
            ->exists();
    }
}

<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('matches', function (Blueprint $table) {
            $table->id();
            $table->foreignId('inviting_team_id')->constrained('teams')->restrictOnDelete();
            $table->foreignId('invited_team_id')->constrained('teams')->restrictOnDelete();
            $table->foreignId('created_by_user_id')->constrained('users')->restrictOnDelete();
            $table->foreignId('field_id')->nullable()->constrained('fields')->nullOnDelete();
            $table->string('field_name', 150);
            $table->date('match_date');
            $table->time('match_time');
            $table->dateTime('scheduled_at');
            $table->json('alternative_days')->nullable();
            $table->text('observations')->nullable();
            $table->enum('status', ['proposed', 'confirmed', 'realized', 'cancelled'])->default('proposed');
            $table->string('cancellation_reason', 300)->nullable();
            $table->foreignId('cancelled_by_user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('confirmed_at')->nullable();
            $table->timestamp('realized_at')->nullable();
            $table->timestamp('cancelled_at')->nullable();
            $table->timestamp('reminder_sent_at')->nullable();
            $table->timestamps();

            $table->index(['inviting_team_id', 'status', 'scheduled_at'], 'idx_matches_inviting');
            $table->index(['invited_team_id', 'status', 'scheduled_at'], 'idx_matches_invited');
            $table->index(['status', 'scheduled_at'], 'idx_matches_status_sched');
        });

        Schema::create('match_results', function (Blueprint $table) {
            $table->id();
            $table->foreignId('match_id')->unique()->constrained('matches')->cascadeOnDelete();
            $table->unsignedTinyInteger('inviting_team_score');
            $table->unsignedTinyInteger('invited_team_score');
            $table->foreignId('submitted_by_team_id')->constrained('teams')->restrictOnDelete();
            $table->foreignId('submitted_by_user_id')->constrained('users')->restrictOnDelete();
            $table->enum('status', ['submitted', 'confirmed', 'contested'])->default('submitted');
            $table->foreignId('confirmed_by_user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('confirmed_at')->nullable();
            $table->foreignId('contested_by_user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('contested_reason', 400)->nullable();
            $table->timestamp('contested_at')->nullable();
            $table->timestamp('stats_applied_at')->nullable();
            $table->timestamps();
        });

        Schema::create('match_goals', function (Blueprint $table) {
            $table->id();
            $table->foreignId('match_id')->constrained('matches')->cascadeOnDelete();
            $table->foreignId('team_id')->constrained('teams')->cascadeOnDelete();
            $table->foreignId('player_user_id')->constrained('users')->cascadeOnDelete();
            $table->unsignedTinyInteger('goals_count')->default(1);
            $table->timestamps();

            $table->unique(['match_id', 'team_id', 'player_user_id'], 'uq_match_team_player_goal');
            $table->index('player_user_id');
        });

        Schema::create('match_status_logs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('match_id')->constrained('matches')->cascadeOnDelete();
            $table->string('from_status', 30)->nullable();
            $table->string('to_status', 30);
            $table->foreignId('actor_user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->json('metadata')->nullable();
            $table->timestamp('created_at')->useCurrent();

            $table->index(['match_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('match_status_logs');
        Schema::dropIfExists('match_goals');
        Schema::dropIfExists('match_results');
        Schema::dropIfExists('matches');
    }
};

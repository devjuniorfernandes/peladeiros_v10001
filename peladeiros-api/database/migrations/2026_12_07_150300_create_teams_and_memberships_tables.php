<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('teams', function (Blueprint $table) {
            $table->id();
            $table->foreignId('created_by_user_id')->constrained('users')->restrictOnDelete();
            $table->string('name', 120);
            $table->string('slug', 140)->unique();
            $table->string('emblem_path', 255)->nullable();
            $table->string('cover_path', 255)->nullable();
            $table->foreignId('province_id')->constrained('provinces')->restrictOnDelete();
            $table->foreignId('municipality_id')->constrained('municipalities')->restrictOnDelete();
            $table->string('description', 500);
            $table->foreignId('favorite_field_id')->nullable()->constrained('fields')->nullOnDelete();
            $table->string('favorite_field_custom', 150)->nullable();
            $table->json('available_days')->nullable();
            $table->boolean('is_accepting_players')->default(true);
            $table->unsignedInteger('matches_count')->default(0);
            $table->unsignedInteger('active_players_count')->default(0);
            $table->unsignedInteger('wins_count')->default(0);
            $table->unsignedInteger('draws_count')->default(0);
            $table->unsignedInteger('losses_count')->default(0);
            $table->timestamps();
            $table->softDeletes();

            $table->index(['province_id', 'municipality_id']);
            $table->index('name');
            $table->index(['is_accepting_players', 'province_id']);
        });

        Schema::create('team_memberships', function (Blueprint $table) {
            $table->id();
            $table->foreignId('team_id')->constrained('teams')->cascadeOnDelete();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->enum('role', ['manager', 'member'])->default('member');
            $table->enum('status', ['active', 'left', 'removed'])->default('active');
            $table->tinyInteger('active_flag')->nullable()->storedAs("CASE WHEN status = 'active' THEN 1 ELSE NULL END");
            $table->unsignedTinyInteger('jersey_number')->nullable();
            $table->timestamp('joined_at');
            $table->timestamp('ended_at')->nullable();
            $table->timestamps();

            $table->unique(['team_id', 'user_id', 'active_flag'], 'uq_team_user_active');
            $table->index(['user_id', 'status']);
            $table->index(['team_id', 'role', 'status']);
        });

        Schema::create('team_membership_requests', function (Blueprint $table) {
            $table->id();
            $table->foreignId('team_id')->constrained('teams')->cascadeOnDelete();
            $table->foreignId('player_user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('initiated_by_user_id')->constrained('users')->cascadeOnDelete();
            $table->enum('direction', ['player_to_team', 'team_to_player']);
            $table->enum('status', ['pending', 'accepted', 'rejected', 'cancelled'])->default('pending');
            $table->tinyInteger('pending_flag')->nullable()->storedAs("CASE WHEN status = 'pending' THEN 1 ELSE NULL END");
            $table->string('message', 300)->nullable();
            $table->foreignId('responded_by_user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('responded_at')->nullable();
            $table->timestamps();

            $table->unique(['team_id', 'player_user_id', 'pending_flag'], 'uq_team_player_pending_req');
            $table->index(['player_user_id', 'direction', 'status'], 'idx_req_player_dir_status');
            $table->index(['team_id', 'direction', 'status'], 'idx_req_team_dir_status');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('team_membership_requests');
        Schema::dropIfExists('team_memberships');
        Schema::dropIfExists('teams');
    }
};

<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('teams', function (Blueprint $table) {
            $table->boolean('is_official')->default(false)->after('is_accepting_players');
            $table->index('is_official');
        });

        Schema::table('matches', function (Blueprint $table) {
            $table->boolean('is_open_for_players')->default(false)->after('observations');
            $table->unsignedSmallInteger('open_slots_limit')->nullable()->after('is_open_for_players');
            $table->index(['is_open_for_players', 'status', 'scheduled_at'], 'matches_open_discovery_idx');
        });

        Schema::create('match_open_participants', function (Blueprint $table) {
            $table->id();
            $table->foreignId('match_id')->constrained('matches')->cascadeOnDelete();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->timestamp('joined_at')->useCurrent();
            $table->timestamps();

            $table->unique(['match_id', 'user_id']);
            $table->index('user_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('match_open_participants');

        Schema::table('matches', function (Blueprint $table) {
            $table->dropIndex('matches_open_discovery_idx');
            $table->dropColumn(['is_open_for_players', 'open_slots_limit']);
        });

        Schema::table('teams', function (Blueprint $table) {
            $table->dropIndex(['is_official']);
            $table->dropColumn('is_official');
        });
    }
};

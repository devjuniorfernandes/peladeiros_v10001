<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('player_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained('users')->cascadeOnDelete();
            $table->string('full_name', 120);
            $table->string('photo_path', 255)->nullable();
            $table->foreignId('province_id')->constrained('provinces')->restrictOnDelete();
            $table->foreignId('municipality_id')->constrained('municipalities')->restrictOnDelete();
            $table->enum('position', ['goalkeeper', 'defender', 'midfielder', 'forward']);
            $table->string('bio', 300)->nullable();
            $table->unsignedInteger('matches_count')->default(0);
            $table->unsignedInteger('goals_count')->default(0);
            $table->unsignedInteger('active_teams_count')->default(0);
            $table->timestamps();

            $table->index(['province_id', 'municipality_id', 'position'], 'idx_player_loc_pos');
            $table->index('position');
            $table->index('full_name');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('player_profiles');
    }
};

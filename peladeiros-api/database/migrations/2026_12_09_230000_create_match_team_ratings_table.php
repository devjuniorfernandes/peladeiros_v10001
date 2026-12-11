<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('match_team_ratings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('match_id')->constrained('matches')->cascadeOnDelete();
            $table->foreignId('rater_user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('rater_team_id')->constrained('teams')->cascadeOnDelete();
            $table->foreignId('rated_team_id')->constrained('teams')->cascadeOnDelete();
            $table->unsignedTinyInteger('rating');
            $table->string('comment', 400)->nullable();
            $table->timestamps();

            $table->unique(['match_id', 'rater_user_id', 'rated_team_id'], 'match_team_ratings_unique');
            $table->index('rated_team_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('match_team_ratings');
    }
};

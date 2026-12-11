<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('match_attendances', function (Blueprint $table) {
            $table->id();
            $table->foreignId('match_id')->constrained('matches')->cascadeOnDelete();
            $table->foreignId('team_id')->constrained('teams')->cascadeOnDelete();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->enum('status', ['going', 'not_going']);
            $table->timestamp('responded_at')->useCurrent();
            $table->timestamps();

            $table->unique(['match_id', 'user_id']);
            $table->index(['match_id', 'team_id', 'status']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('match_attendances');
    }
};

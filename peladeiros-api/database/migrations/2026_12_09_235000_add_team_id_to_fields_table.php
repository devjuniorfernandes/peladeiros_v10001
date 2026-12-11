<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('fields', function (Blueprint $table) {
            $table->foreignId('team_id')->nullable()->after('created_by_user_id')->constrained('teams')->nullOnDelete();
            $table->index(['team_id', 'is_verified']);
        });
    }

    public function down(): void
    {
        Schema::table('fields', function (Blueprint $table) {
            $table->dropIndex(['team_id', 'is_verified']);
            $table->dropConstrainedForeignId('team_id');
        });
    }
};

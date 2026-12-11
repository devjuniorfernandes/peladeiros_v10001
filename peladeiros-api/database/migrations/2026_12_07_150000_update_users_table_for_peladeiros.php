<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('name')->nullable()->change();
            $table->string('email')->nullable()->change();
            $table->string('password')->nullable()->change();

            $table->string('firebase_uid', 128)->nullable()->unique()->after('id');
            $table->string('phone_e164', 20)->nullable()->unique()->after('firebase_uid');
            $table->timestamp('onboarding_completed_at')->nullable()->after('phone_e164');
            $table->enum('status', ['active', 'suspended', 'deleted'])->default('active')->after('onboarding_completed_at');
            $table->timestamp('last_login_at')->nullable()->after('status');
            $table->softDeletes();

            $table->index('status');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropIndex(['status']);
            $table->dropSoftDeletes();
            $table->dropColumn([
                'firebase_uid',
                'phone_e164',
                'onboarding_completed_at',
                'status',
                'last_login_at',
            ]);
        });
    }
};

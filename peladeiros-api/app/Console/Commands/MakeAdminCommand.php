<?php

namespace App\Console\Commands;

use App\Models\User;
use Illuminate\Console\Command;

class MakeAdminCommand extends Command
{
    protected $signature = 'peladeiros:make-admin
                            {email : Email da conta administradora}
                            {--password= : Palavra-passe (se a conta ainda não existir)}
                            {--name=Administrador Peladeiros : Nome do administrador}';

    protected $description = 'Cria ou promove um utilizador a Administrador Geral do Backoffice Peladeiros.';

    public function handle(): int
    {
        $email = mb_strtolower(trim((string) $this->argument('email')));
        $user = User::withTrashed()->where('email', $email)->first();

        if ($user) {
            if ($user->trashed()) {
                $user->restore();
            }
            $user->forceFill([
                'is_admin' => true,
                'status' => 'active',
            ]);
            if ($this->option('password')) {
                $user->password = (string) $this->option('password');
            }
            $user->save();

            $this->info("Utilizador {$email} promovido a Administrador Geral com sucesso!");

            return self::SUCCESS;
        }

        $password = (string) ($this->option('password') ?: $this->secret('Define uma palavra-passe (mín. 6 caracteres)'));
        if (mb_strlen($password) < 6) {
            $this->error('A palavra-passe deve ter pelo menos 6 caracteres.');

            return self::FAILURE;
        }

        User::query()->create([
            'name' => (string) $this->option('name'),
            'email' => $email,
            'password' => $password,
            'status' => 'active',
            'is_admin' => true,
            'onboarding_completed_at' => now(),
        ]);

        $this->info("Conta de Administrador Geral criada com sucesso para {$email}!");

        return self::SUCCESS;
    }
}

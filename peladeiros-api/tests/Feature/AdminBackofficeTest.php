<?php

namespace Tests\Feature;

use App\Models\Field;
use App\Models\Municipality;
use App\Models\Province;
use App\Models\Team;
use App\Models\User;
use Database\Seeders\AngolaLocationsSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AdminBackofficeTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(AngolaLocationsSeeder::class);
    }

    public function test_non_admin_cannot_access_backoffice_and_admin_can_manage_everything(): void
    {
        $luanda = Province::query()->where('code', 'LUA')->firstOrFail();
        $talatona = Municipality::query()->where('province_id', $luanda->id)->where('name', 'Talatona')->firstOrFail();

        $regularUser = User::query()->create([
            'name' => 'Jogador Comum',
            'email' => 'comum@peladeiros.ao',
            'password' => 'secret123',
            'is_admin' => false,
        ]);

        // Guest redirected to admin login
        $this->get('/admin')->assertRedirect('/admin/login');

        // Regular user cannot log into backoffice
        $this->post('/admin/login', [
            'email' => 'comum@peladeiros.ao',
            'password' => 'secret123',
        ])->assertSessionHasErrors('email');

        // Create admin via artisan command
        $this->artisan('peladeiros:make-admin', [
            'email' => 'gestor@peladeiros.ao',
            '--password' => 'admin123',
            '--name' => 'Gestor Peladeiros',
        ])->assertSuccessful();

        $admin = User::query()->where('email', 'gestor@peladeiros.ao')->firstOrFail();
        $this->assertTrue($admin->is_admin);

        // Admin logs in
        $this->post('/admin/login', [
            'email' => 'gestor@peladeiros.ao',
            'password' => 'admin123',
        ])->assertRedirect('/admin');

        // All backoffice pages load 200 OK
        $this->actingAs($admin)->get('/admin')->assertOk()->assertSee('Visão Geral da Plataforma');
        $this->actingAs($admin)->get('/admin/teams')->assertOk();
        $this->actingAs($admin)->get('/admin/fields')->assertOk();
        $this->actingAs($admin)->get('/admin/matches')->assertOk();
        $this->actingAs($admin)->get('/admin/users')->assertOk();
        $this->actingAs($admin)->get('/admin/locations')->assertOk();
        $this->actingAs($admin)->get('/admin/notifications')->assertOk();

        // Admin marks a player-created team as Official
        $team = Team::query()->create([
            'created_by_user_id' => $regularUser->id,
            'name' => 'Benfica Amador FC',
            'slug' => 'benfica-amador-fc',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa de teste.',
            'is_official' => false,
        ]);

        $this->actingAs($admin)
            ->post("/admin/teams/{$team->id}/toggle-official")
            ->assertRedirect();

        $this->assertTrue($team->fresh()->is_official);

        // Admin creates an official field
        $this->actingAs($admin)->post('/admin/fields', [
            'name' => 'Campo Oficial da Cidadela',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'is_verified' => 1,
        ])->assertRedirect();

        $this->assertDatabaseHas('fields', [
            'name' => 'Campo Oficial da Cidadela',
            'is_verified' => true,
        ]);

        // Admin adds a new municipality
        $this->actingAs($admin)->post('/admin/locations/municipalities', [
            'province_id' => $luanda->id,
            'name' => 'Zango 4',
        ])->assertRedirect();

        $this->assertDatabaseHas('municipalities', [
            'province_id' => $luanda->id,
            'name' => 'Zango 4',
        ]);

        // Admin suspends regular user
        $this->actingAs($admin)
            ->post("/admin/users/{$regularUser->id}/toggle-status")
            ->assertRedirect();

        $this->assertSame('suspended', $regularUser->fresh()->status);

        // Ensure Field model exists check
        $this->assertSame(1, Field::query()->where('is_verified', true)->count());

        // Admin creates an Official Team from Backoffice & views details
        $this->actingAs($admin)->post('/admin/teams', [
            'name' => 'Clube Oficial Luanda',
            'province_id' => $luanda->id,
            'municipality_id' => $talatona->id,
            'description' => 'Equipa oficial criada pelo backoffice.',
            'is_official' => 1,
        ])->assertRedirect();

        $officialTeam = Team::query()->where('name', 'Clube Oficial Luanda')->firstOrFail();
        $this->assertTrue($officialTeam->is_official);

        $this->actingAs($admin)->get("/admin/teams/{$officialTeam->id}")
            ->assertOk()
            ->assertSee('Clube Oficial Luanda');

        // Player reports team via Mobile API
        $reporter = User::query()->create([
            'name' => 'Denunciante',
            'email' => 'denunciante@peladeiros.ao',
            'password' => 'secret123',
        ]);

        $reportId = $this->actingAs($reporter, 'sanctum')
            ->postJson("/api/v1/teams/{$officialTeam->id}/report", [
                'reason' => 'no_show',
                'description' => 'Não compareceram ao jogo marcado.',
            ])
            ->assertCreated()
            ->json('data.id');

        // Duplicate pending report blocked
        $this->actingAs($reporter, 'sanctum')
            ->postJson("/api/v1/teams/{$officialTeam->id}/report", [
                'reason' => 'no_show',
            ])
            ->assertUnprocessable();

        // Admin views and resolves report in Backoffice
        $this->actingAs($admin)->get('/admin/reports')
            ->assertOk()
            ->assertSee('Clube Oficial Luanda');

        $this->actingAs($admin)->post("/admin/reports/{$reportId}", [
            'status' => 'resolved',
            'admin_notes' => 'Equipa advertida pela administração.',
        ])->assertRedirect();

        $this->assertDatabaseHas('team_reports', [
            'id' => $reportId,
            'status' => 'resolved',
        ]);
    }
}

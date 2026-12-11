<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\AngolaLocationsSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AppSettingsDistributionTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(AngolaLocationsSeeder::class);
    }

    public function test_backoffice_manages_store_links_and_app_update_notice(): void
    {
        $admin = User::query()->create([
            'name' => 'Admin Peladeiros',
            'email' => 'admin@peladeiros.ao',
            'password' => 'secret123',
            'status' => 'active',
            'is_admin' => true,
        ]);

        // Default config has update notice disabled and null links
        $this->getJson('/api/v1/public/app-config')
            ->assertOk()
            ->assertJsonPath('data.app_store_url', null)
            ->assertJsonPath('data.google_play_url', null)
            ->assertJsonPath('data.update_notice.enabled', false);

        // Admin opens settings page
        $this->actingAs($admin)
            ->get('/admin/app-settings')
            ->assertOk()
            ->assertSee('Links para Baixar a App nas Lojas');

        // Admin saves store links and enables update notice
        $this->actingAs($admin)
            ->post('/admin/app-settings', [
                'google_play_url' => 'https://play.google.com/store/apps/details?id=ao.peladeiros.app',
                'app_store_url' => 'https://apps.apple.com/app/peladeiros/id1234567890',
                'update_notice_enabled' => '1',
                'update_notice_force' => '0',
                'update_notice_version' => '1.2.0',
                'update_notice_title' => 'Peladeiros 1.2 chegou!',
                'update_notice_message' => 'Atualiza agora para novas funcionalidades e melhorias.',
            ])
            ->assertRedirect();

        // Public API reflects new links and active update notice
        $this->getJson('/api/v1/public/app-config')
            ->assertOk()
            ->assertJsonPath('data.google_play_url', 'https://play.google.com/store/apps/details?id=ao.peladeiros.app')
            ->assertJsonPath('data.app_store_url', 'https://apps.apple.com/app/peladeiros/id1234567890')
            ->assertJsonPath('data.update_notice.enabled', true)
            ->assertJsonPath('data.update_notice.force', false)
            ->assertJsonPath('data.update_notice.latest_version', '1.2.0')
            ->assertJsonPath('data.update_notice.title', 'Peladeiros 1.2 chegou!');

        // Landing page shows active store links
        $this->get('/')
            ->assertOk()
            ->assertSee('https://play.google.com/store/apps/details?id=ao.peladeiros.app')
            ->assertSee('https://apps.apple.com/app/peladeiros/id1234567890');

        // Admin turns off update notice
        $this->actingAs($admin)
            ->post('/admin/app-settings', [
                'google_play_url' => 'https://play.google.com/store/apps/details?id=ao.peladeiros.app',
                'app_store_url' => 'https://apps.apple.com/app/peladeiros/id1234567890',
            ])
            ->assertRedirect();

        $this->getJson('/api/v1/public/app-config')
            ->assertOk()
            ->assertJsonPath('data.update_notice.enabled', false);
    }
}

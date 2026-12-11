<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AppSetting extends Model
{
    protected $fillable = [
        'key',
        'value',
    ];

    public const KEY_APP_STORE_URL = 'app_store_url';
    public const KEY_GOOGLE_PLAY_URL = 'google_play_url';
    public const KEY_UPDATE_ENABLED = 'update_notice_enabled';
    public const KEY_UPDATE_FORCE = 'update_notice_force';
    public const KEY_UPDATE_VERSION = 'update_notice_version';
    public const KEY_UPDATE_TITLE = 'update_notice_title';
    public const KEY_UPDATE_MESSAGE = 'update_notice_message';

    public static function getValue(string $key, ?string $default = null): ?string
    {
        try {
            $value = static::query()->where('key', $key)->value('value');

            return $value !== null ? (string) $value : $default;
        } catch (\Throwable) {
            return $default;
        }
    }

    public static function setValue(string $key, ?string $value): void
    {
        static::query()->updateOrCreate(
            ['key' => $key],
            ['value' => $value]
        );
    }

    /**
     * @return array{
     *     app_store_url: ?string,
     *     google_play_url: ?string,
     *     update_notice: array{
     *         enabled: bool,
     *         force: bool,
     *         latest_version: ?string,
     *         title: string,
     *         message: string
     *     }
     * }
     */
    public static function appDistributionConfig(): array
    {
        $rows = [];
        try {
            $rows = static::query()->pluck('value', 'key')->all();
        } catch (\Throwable) {
            // Safe fallback before migration runs
        }

        $appStoreUrl = trim((string) ($rows[self::KEY_APP_STORE_URL] ?? ''));
        $googlePlayUrl = trim((string) ($rows[self::KEY_GOOGLE_PLAY_URL] ?? ''));
        $latestVersion = trim((string) ($rows[self::KEY_UPDATE_VERSION] ?? ''));
        $title = trim((string) ($rows[self::KEY_UPDATE_TITLE] ?? ''));
        $message = trim((string) ($rows[self::KEY_UPDATE_MESSAGE] ?? ''));

        return [
            'app_store_url' => $appStoreUrl !== '' ? $appStoreUrl : null,
            'google_play_url' => $googlePlayUrl !== '' ? $googlePlayUrl : null,
            'update_notice' => [
                'enabled' => filter_var($rows[self::KEY_UPDATE_ENABLED] ?? false, FILTER_VALIDATE_BOOLEAN),
                'force' => filter_var($rows[self::KEY_UPDATE_FORCE] ?? false, FILTER_VALIDATE_BOOLEAN),
                'latest_version' => $latestVersion !== '' ? $latestVersion : null,
                'title' => $title !== '' ? $title : 'Nova atualização disponível!',
                'message' => $message !== ''
                    ? $message
                    : 'Existe uma nova versão da App Peladeiros com melhorias e novidades. Atualiza já na loja!',
            ],
        ];
    }
}

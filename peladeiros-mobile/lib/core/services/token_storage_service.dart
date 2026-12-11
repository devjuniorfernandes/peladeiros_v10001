import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorageService {
  TokenStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'peladeiros_sanctum_token';
  static const _themeKey = 'peladeiros_theme_mode';
  static const _zoneKey = 'peladeiros_active_zone';
  final FlutterSecureStorage _storage;

  Future<void> saveToken(String token) => _storage.write(key: _tokenKey, value: token);

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> clearToken() => _storage.delete(key: _tokenKey);

  Future<void> saveThemeMode(String mode) =>
      _storage.write(key: _themeKey, value: mode);

  Future<String?> readThemeMode() => _storage.read(key: _themeKey);

  Future<void> saveActiveZoneJson(String json) =>
      _storage.write(key: _zoneKey, value: json);

  Future<String?> readActiveZoneJson() => _storage.read(key: _zoneKey);
}

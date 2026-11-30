import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/storage_keys.dart';

/// Abstraction for secure storage of authentication tokens.
abstract interface class TokenStorage {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveTokens({required String accessToken, String? refreshToken});
  Future<void> clearTokens();
}

/// Stores access/refresh tokens in [FlutterSecureStorage] and transparently
/// migrates existing Play Store users' legacy SharedPreferences `token` key.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({
    FlutterSecureStorage? secureStorage,
    Future<SharedPreferences> Function()? prefsProvider,
  }) : _secureStorage =
           secureStorage ??
           const FlutterSecureStorage(
             aOptions: AndroidOptions(encryptedSharedPreferences: true),
           ),
       _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  final FlutterSecureStorage _secureStorage;
  final Future<SharedPreferences> Function() _prefsProvider;

  @override
  Future<String?> getAccessToken() async {
    try {
      final secureToken = await _secureStorage.read(
        key: StorageKeys.secureAccessToken,
      );
      if (secureToken != null && secureToken.isNotEmpty) {
        return secureToken;
      }
    } catch (_) {
      // Fall back to legacy token check if secure keystore read fails.
    }

    // One-time transparent migration from legacy SharedPreferences token.
    final prefs = await _prefsProvider();
    final legacyToken = prefs.getString(StorageKeys.legacyToken);
    if (legacyToken != null && legacyToken.isNotEmpty) {
      await _writeSecurely(StorageKeys.secureAccessToken, legacyToken);
      await prefs.remove(StorageKeys.legacyToken);
      return legacyToken;
    }
    return null;
  }

  @override
  Future<String?> getRefreshToken() async {
    try {
      final token = await _secureStorage.read(
        key: StorageKeys.secureRefreshToken,
      );
      return (token != null && token.isNotEmpty) ? token : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _writeSecurely(StorageKeys.secureAccessToken, accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _writeSecurely(StorageKeys.secureRefreshToken, refreshToken);
    }
    // Remove any legacy plaintext token left in SharedPreferences.
    final prefs = await _prefsProvider();
    if (prefs.containsKey(StorageKeys.legacyToken)) {
      await prefs.remove(StorageKeys.legacyToken);
    }
  }

  @override
  Future<void> clearTokens() async {
    try {
      await _secureStorage.delete(key: StorageKeys.secureAccessToken);
      await _secureStorage.delete(key: StorageKeys.secureRefreshToken);
    } catch (_) {
      // Ignore secure keystore cleanup failures during logout.
    }
    final prefs = await _prefsProvider();
    await prefs.remove(StorageKeys.legacyToken);
  }

  Future<void> _writeSecurely(String key, String value) async {
    try {
      await _secureStorage.write(key: key, value: value);
    } catch (_) {
      // Keep non-fatal if platform keystore is unavailable in test/emulator.
    }
  }
}

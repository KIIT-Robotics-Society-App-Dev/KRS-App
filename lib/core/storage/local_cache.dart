import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Safe SharedPreferences wrapper with corruption-tolerant JSON helpers.
class LocalCache {
  LocalCache({Future<SharedPreferences> Function()? prefsProvider})
    : _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _prefsProvider;

  Future<String?> getString(String key) async {
    final prefs = await _prefsProvider();
    return prefs.getString(key);
  }

  Future<void> setString(String key, String value) async {
    final prefs = await _prefsProvider();
    await prefs.setString(key, value);
  }

  Future<void> remove(String key) async {
    final prefs = await _prefsProvider();
    await prefs.remove(key);
  }

  Future<void> clearAll() async {
    final prefs = await _prefsProvider();
    await prefs.clear();
  }

  Future<T?> readJson<T>(String key, T Function(dynamic decoded) parser) async {
    final raw = await getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return parser(decoded);
    } catch (_) {
      // Clear corrupted cache payload rather than crashing app startup.
      await remove(key);
      return null;
    }
  }

  Future<void> writeJson(String key, Object value) async {
    await setString(key, jsonEncode(value));
  }
}

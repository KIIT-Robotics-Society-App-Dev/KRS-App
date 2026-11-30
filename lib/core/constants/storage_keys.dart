/// Keys used for secure token storage and non-sensitive user preferences.
/// Preserves existing SharedPreferences key names for Play Store upgrade safety.
abstract final class StorageKeys {
  // Secure storage keys
  static const String secureAccessToken = 'krs_secure_access_token';
  static const String secureRefreshToken = 'krs_secure_refresh_token';

  // Legacy SharedPreferences token key (migrated transparently to secure storage)
  static const String legacyToken = 'token';

  // User session metadata keys in SharedPreferences
  static const String userId = 'userId';
  static const String name = 'name';
  static const String email = 'email';
  static const String designation = 'designation';
  static const String domain = 'domain';
  static const String image = 'image';
  static const String status = 'status';
  static const String roll = 'roll';
  static const String legacyRollNo = 'rollNo';
  static const String phone = 'phone';
  static const String branch = 'branch';
  static const String year = 'year';
  static const String fcmToken = 'fcm_token';
}

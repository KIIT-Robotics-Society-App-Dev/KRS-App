import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/local_cache.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/auth_user.dart';

abstract interface class AuthLocalDataSource {
  Future<void> saveSession({
    required String? accessToken,
    String? refreshToken,
    required AuthUser user,
  });

  Future<void> saveUser(AuthUser user);
  Future<AuthUser?> getCachedUser();
  Future<String?> getAccessToken();
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl({
    required TokenStorage tokenStorage,
    required LocalCache localCache,
  }) : _tokenStorage = tokenStorage,
       _localCache = localCache;

  final TokenStorage _tokenStorage;
  final LocalCache _localCache;

  @override
  Future<void> saveSession({
    required String? accessToken,
    String? refreshToken,
    required AuthUser user,
  }) async {
    if (accessToken != null && accessToken.isNotEmpty) {
      await _tokenStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    }
    await saveUser(user);
  }

  @override
  Future<void> saveUser(AuthUser user) async {
    if (user.id.isNotEmpty) {
      await _localCache.setString(StorageKeys.userId, user.id);
    }
    await _localCache.setString(StorageKeys.name, user.name);
    await _localCache.setString(StorageKeys.email, user.email);
    await _localCache.setString(StorageKeys.designation, user.designation);
    await _localCache.setString(StorageKeys.domain, user.domain);
    await _localCache.setString(StorageKeys.image, user.image);
    await _localCache.setString(StorageKeys.status, user.status);
    await _localCache.setString(StorageKeys.roll, user.roll);
    await _localCache.setString(StorageKeys.phone, user.phone);
    await _localCache.setString(StorageKeys.branch, user.branch);
    await _localCache.setString(StorageKeys.year, user.year);
  }

  @override
  Future<AuthUser?> getCachedUser() async {
    final userId = await _localCache.getString(StorageKeys.userId) ?? '';
    final name = await _localCache.getString(StorageKeys.name);
    final email = await _localCache.getString(StorageKeys.email);
    if (userId.isEmpty &&
        (name == null || name.isEmpty) &&
        (email == null || email.isEmpty)) {
      return null;
    }

    final roll =
        await _localCache.getString(StorageKeys.roll) ??
        await _localCache.getString(StorageKeys.legacyRollNo) ??
        '';

    return AuthUser(
      id: userId,
      name: name ?? '',
      email: email ?? '',
      designation:
          await _localCache.getString(StorageKeys.designation) ?? 'Member',
      domain: await _localCache.getString(StorageKeys.domain) ?? '',
      image: await _localCache.getString(StorageKeys.image) ?? '',
      status: await _localCache.getString(StorageKeys.status) ?? 'pending',
      roll: roll,
      phone: await _localCache.getString(StorageKeys.phone) ?? '',
      branch: await _localCache.getString(StorageKeys.branch) ?? '',
      year: await _localCache.getString(StorageKeys.year) ?? '',
    );
  }

  @override
  Future<String?> getAccessToken() => _tokenStorage.getAccessToken();

  @override
  Future<void> clearSession() async {
    await _tokenStorage.clearTokens();
    await _localCache.clearAll();
  }
}

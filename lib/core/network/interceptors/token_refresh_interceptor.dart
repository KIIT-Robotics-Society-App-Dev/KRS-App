import 'dart:async';

import 'package:dio/dio.dart';

import '../../constants/api_endpoints.dart';
import '../../storage/token_storage.dart';
import '../session_manager.dart';

/// Coordinates 401 responses:
/// - Prevents multiple concurrent refresh calls via a shared [Completer].
/// - Queues waiting requests until refresh resolves and retries each once.
/// - Clears invalid sessions securely if refresh is unavailable or fails.
class TokenRefreshInterceptor extends Interceptor {
  TokenRefreshInterceptor({
    required Dio client,
    required Dio refreshClient,
    required TokenStorage tokenStorage,
    required SessionManager sessionManager,
    Future<void> Function()? onClearSession,
  }) : _client = client,
       _refreshClient = refreshClient,
       _tokenStorage = tokenStorage,
       _sessionManager = sessionManager,
       _onClearSession = onClearSession;

  final Dio _client;
  final Dio _refreshClient;
  final TokenStorage _tokenStorage;
  final SessionManager _sessionManager;
  final Future<void> Function()? _onClearSession;

  Completer<String?>? _refreshCompleter;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final options = err.requestOptions;
    final skipAuth = options.extra['skipAuth'] == true;
    final alreadyRetried = options.extra['_retried'] == true;

    if (statusCode != 401 || skipAuth || alreadyRetried) {
      handler.next(err);
      return;
    }

    final newAccessToken = await _coordinateRefresh();
    if (newAccessToken == null || newAccessToken.isEmpty) {
      await _invalidateSession();
      handler.next(err);
      return;
    }

    options.extra['_retried'] = true;
    options.headers['Authorization'] = 'Bearer $newAccessToken';
    try {
      final response = await _client.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        await _invalidateSession();
      }
      handler.next(retryError);
    }
  }

  Future<String?> _coordinateRefresh() async {
    final existing = _refreshCompleter;
    if (existing != null) {
      return existing.future;
    }

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        completer.complete(null);
        return null;
      }

      final response = await _refreshClient.post<dynamic>(
        ApiEndpoints.refreshToken,
        data: {'refreshToken': refreshToken},
        options: Options(extra: {'skipAuth': true}),
      );

      final data = response.data;
      if (response.statusCode == 200 && data is Map) {
        final newAccess = (data['token'] ?? data['accessToken'])?.toString();
        final newRefresh = data['refreshToken']?.toString();
        if (newAccess != null && newAccess.isNotEmpty) {
          await _tokenStorage.saveTokens(
            accessToken: newAccess,
            refreshToken: newRefresh,
          );
          completer.complete(newAccess);
          return newAccess;
        }
      }
      completer.complete(null);
      return null;
    } catch (_) {
      completer.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<void> _invalidateSession() async {
    await _tokenStorage.clearTokens();
    if (_onClearSession != null) {
      await _onClearSession();
    }
    _sessionManager.notifySessionExpired();
  }
}

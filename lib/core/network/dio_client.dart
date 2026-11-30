import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/token_refresh_interceptor.dart';
import 'session_manager.dart';

/// Factory and thin wrapper around a centrally configured [Dio] instance.
class DioClient {
  DioClient({
    required AppConfig config,
    required TokenStorage tokenStorage,
    required SessionManager sessionManager,
    Dio? dio,
    Dio? refreshDio,
    HttpClientAdapter? adapter,
    Future<void> Function()? onClearSession,
  }) : dio = dio ?? _createBaseDio(config) {
    final refreshClient = refreshDio ?? _createBaseDio(config);
    if (adapter != null) {
      this.dio.httpClientAdapter = adapter;
      refreshClient.httpClientAdapter = adapter;
    }

    this.dio.interceptors.addAll([
      AuthInterceptor(tokenStorage),
      TokenRefreshInterceptor(
        client: this.dio,
        refreshClient: refreshClient,
        tokenStorage: tokenStorage,
        sessionManager: sessionManager,
        onClearSession: onClearSession,
      ),
      ErrorInterceptor(),
      SafeLoggingInterceptor(),
    ]);
  }

  final Dio dio;

  static Dio _createBaseDio(AppConfig config) {
    return Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        sendTimeout: config.sendTimeout,
        receiveTimeout: config.receiveTimeout,
        responseType: ResponseType.json,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
  }
}

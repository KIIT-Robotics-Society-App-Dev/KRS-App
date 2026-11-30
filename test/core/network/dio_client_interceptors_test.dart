import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/config/app_config.dart';
import 'package:krs_app/core/constants/api_endpoints.dart';
import 'package:krs_app/core/error/error_mapper.dart';
import 'package:krs_app/core/error/exceptions.dart';
import 'package:krs_app/core/error/failures.dart';
import 'package:krs_app/core/network/dio_client.dart';
import 'package:krs_app/core/network/interceptors/logging_interceptor.dart';
import 'package:krs_app/core/network/session_manager.dart';
import 'package:krs_app/core/storage/token_storage.dart';

class InMemoryTokenStorage implements TokenStorage {
  String? accessToken;
  String? refreshToken;
  int clearCount = 0;

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
    clearCount++;
  }

  @override
  Future<String?> getAccessToken() async => accessToken;

  @override
  Future<String?> getRefreshToken() async => refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    this.accessToken = accessToken;
    if (refreshToken != null) {
      this.refreshToken = refreshToken;
    }
  }
}

typedef AdapterHandler =
    Future<ResponseBody> Function(
      RequestOptions options,
      Stream<Uint8List>? requestStream,
      Future<void>? cancelFuture,
    );

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this._handler);

  final AdapterHandler _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return _handler(options, requestStream, cancelFuture);
  }
}

ResponseBody jsonResponse(Object body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  group('DioClient & Interceptors', () {
    late InMemoryTokenStorage tokenStorage;
    late SessionManager sessionManager;

    setUp(() {
      tokenStorage = InMemoryTokenStorage();
      sessionManager = SessionManager();
    });

    tearDown(() async {
      await sessionManager.dispose();
    });

    test('configures baseUrl, timeouts, and JSON headers', () {
      final client = DioClient(
        config: AppConfig(
          baseUrl: 'https://example.test',
          googleClientId: 'cid',
        ),
        tokenStorage: tokenStorage,
        sessionManager: sessionManager,
      );

      expect(client.dio.options.baseUrl, 'https://example.test');
      expect(client.dio.options.connectTimeout, const Duration(seconds: 15));
      expect(client.dio.options.sendTimeout, const Duration(seconds: 15));
      expect(client.dio.options.receiveTimeout, const Duration(seconds: 30));
      expect(client.dio.options.headers['Content-Type'], 'application/json');
      expect(client.dio.options.headers['Accept'], 'application/json');
    });

    test(
      'AuthInterceptor attaches Bearer token unless skipAuth is true',
      () async {
        tokenStorage.accessToken = 'secret-jwt';
        String? seenProtectedHeader;
        String? seenPublicHeader;

        final client = DioClient(
          config: AppConfig(
            baseUrl: 'https://example.test',
            googleClientId: '',
          ),
          tokenStorage: tokenStorage,
          sessionManager: sessionManager,
          adapter: FakeHttpClientAdapter((options, _, __) async {
            if (options.path == '/protected') {
              seenProtectedHeader =
                  options.headers['Authorization']?.toString();
            } else {
              seenPublicHeader = options.headers['Authorization']?.toString();
            }
            return jsonResponse({'ok': true}, 200);
          }),
        );

        await client.dio.get<dynamic>('/protected');
        await client.dio.post<dynamic>(
          '/public',
          options: Options(extra: {'skipAuth': true}),
        );

        expect(seenProtectedHeader, 'Bearer secret-jwt');
        expect(seenPublicHeader, isNull);
      },
    );

    test(
      'TokenRefreshInterceptor coordinates concurrent 401s with single refresh and retries safely',
      () async {
        tokenStorage.accessToken = 'expired-token';
        tokenStorage.refreshToken = 'valid-refresh';
        var refreshCalls = 0;

        final client = DioClient(
          config: AppConfig(
            baseUrl: 'https://example.test',
            googleClientId: '',
          ),
          tokenStorage: tokenStorage,
          sessionManager: sessionManager,
          adapter: FakeHttpClientAdapter((options, _, __) async {
            if (options.path == ApiEndpoints.refreshToken) {
              refreshCalls++;
              await Future<void>.delayed(const Duration(milliseconds: 20));
              return jsonResponse({
                'token': 'fresh-token',
                'refreshToken': 'fresh-refresh',
              }, 200);
            }

            final authHeader = options.headers['Authorization'];
            if (authHeader != 'Bearer fresh-token') {
              return jsonResponse({'message': 'Expired'}, 401);
            }
            return jsonResponse({'path': options.path, 'ok': true}, 200);
          }),
        );

        final results = await Future.wait([
          client.dio.get<dynamic>('/api/notices'),
          client.dio.get<dynamic>('/api/mom'),
        ]);

        expect(refreshCalls, 1);
        expect(tokenStorage.accessToken, 'fresh-token');
        expect(tokenStorage.refreshToken, 'fresh-refresh');
        expect(results[0].statusCode, 200);
        expect(results[1].statusCode, 200);
      },
    );

    test(
      'clears session and emits expiration when 401 occurs without refresh token',
      () async {
        tokenStorage.accessToken = 'bad-token';
        var sessionCleared = false;
        var expiredEmitted = false;
        final sub = sessionManager.onSessionExpired.listen((_) {
          expiredEmitted = true;
        });

        final client = DioClient(
          config: AppConfig(
            baseUrl: 'https://example.test',
            googleClientId: '',
          ),
          tokenStorage: tokenStorage,
          sessionManager: sessionManager,
          onClearSession: () async {
            sessionCleared = true;
          },
          adapter: FakeHttpClientAdapter(
            (_, __, ___) async =>
                jsonResponse({'message': 'Unauthorized'}, 401),
          ),
        );

        await expectLater(
          client.dio.get<dynamic>('/api/auth/dashboard'),
          throwsA(
            isA<DioException>().having(
              (e) => e.error,
              'error',
              isA<UnauthorizedException>(),
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(tokenStorage.clearCount, 1);
        expect(sessionCleared, isTrue);
        expect(expiredEmitted, isTrue);
        await sub.cancel();
      },
    );

    test('clears session when refresh endpoint fails with 401', () async {
      tokenStorage.accessToken = 'old';
      tokenStorage.refreshToken = 'expired-refresh';
      var expiredCount = 0;
      final sub = sessionManager.onSessionExpired.listen((_) {
        expiredCount++;
      });

      final client = DioClient(
        config: AppConfig(baseUrl: 'https://example.test', googleClientId: ''),
        tokenStorage: tokenStorage,
        sessionManager: sessionManager,
        adapter: FakeHttpClientAdapter((options, _, __) async {
          if (options.path == ApiEndpoints.refreshToken) {
            return jsonResponse({'message': 'Refresh expired'}, 401);
          }
          return jsonResponse({'message': 'Unauthorized'}, 401);
        }),
      );

      await expectLater(
        client.dio.get<dynamic>('/api/protected'),
        throwsA(isA<DioException>()),
      );
      await Future<void>.delayed(Duration.zero);

      expect(tokenStorage.accessToken, isNull);
      expect(tokenStorage.refreshToken, isNull);
      expect(expiredCount, 1);
      await sub.cancel();
    });

    test('supports request cancellation cleanly', () async {
      final client = DioClient(
        config: AppConfig(baseUrl: 'https://example.test', googleClientId: ''),
        tokenStorage: tokenStorage,
        sessionManager: sessionManager,
        adapter: FakeHttpClientAdapter((_, __, cancelFuture) async {
          await cancelFuture;
          return jsonResponse({'ok': true}, 200);
        }),
      );

      final cancelToken = CancelToken()..cancel('user left screen');
      await expectLater(
        client.dio.get<dynamic>('/api/mom', cancelToken: cancelToken),
        throwsA(
          isA<DioException>().having(
            (e) => ErrorMapper.toFailure(e),
            'failure',
            isA<CancelledFailure>(),
          ),
        ),
      );
    });
  });

  group('ErrorMapper comprehensive mapping', () {
    test('maps every HTTP status code to expected Failure type', () {
      expect(
        ErrorMapper.toFailure(ErrorMapper.mapStatusCode(400, 'Bad input')),
        const ValidationFailure('Bad input', statusCode: 400),
      );
      expect(
        ErrorMapper.toFailure(ErrorMapper.mapStatusCode(401)),
        isA<UnauthorizedFailure>(),
      );
      expect(
        ErrorMapper.toFailure(ErrorMapper.mapStatusCode(403)),
        isA<ForbiddenFailure>(),
      );
      expect(
        ErrorMapper.toFailure(ErrorMapper.mapStatusCode(404)),
        isA<NotFoundFailure>(),
      );
      expect(
        ErrorMapper.toFailure(ErrorMapper.mapStatusCode(409)),
        isA<ConflictFailure>(),
      );
      expect(
        ErrorMapper.toFailure(ErrorMapper.mapStatusCode(422, 'Invalid entity')),
        const ValidationFailure('Invalid entity', statusCode: 422),
      );
      expect(
        ErrorMapper.toFailure(ErrorMapper.mapStatusCode(429)),
        isA<RateLimitFailure>(),
      );
      expect(
        ErrorMapper.toFailure(ErrorMapper.mapStatusCode(500)),
        isA<ServerFailure>(),
      );
      expect(
        ErrorMapper.toFailure(ErrorMapper.mapStatusCode(503)),
        isA<ServerFailure>(),
      );
    });

    test(
      'maps Dio timeout, connection, certificate, format, and unknown errors',
      () {
        final req = RequestOptions(path: '/test');
        expect(
          ErrorMapper.toFailure(
            DioException(
              requestOptions: req,
              type: DioExceptionType.connectionTimeout,
            ),
          ),
          isA<TimeoutFailure>(),
        );
        expect(
          ErrorMapper.toFailure(
            DioException(
              requestOptions: req,
              type: DioExceptionType.sendTimeout,
            ),
          ),
          isA<TimeoutFailure>(),
        );
        expect(
          ErrorMapper.toFailure(
            DioException(
              requestOptions: req,
              type: DioExceptionType.receiveTimeout,
            ),
          ),
          isA<TimeoutFailure>(),
        );
        expect(
          ErrorMapper.toFailure(
            DioException(
              requestOptions: req,
              type: DioExceptionType.transformTimeout,
            ),
          ),
          isA<TimeoutFailure>(),
        );
        expect(
          ErrorMapper.toFailure(
            DioException(
              requestOptions: req,
              type: DioExceptionType.connectionError,
            ),
          ),
          isA<NetworkFailure>(),
        );
        expect(
          ErrorMapper.toFailure(
            DioException(
              requestOptions: req,
              type: DioExceptionType.badCertificate,
            ),
          ),
          isA<NetworkFailure>(),
        );
        expect(
          ErrorMapper.toFailure(
            DioException(
              requestOptions: req,
              type: DioExceptionType.unknown,
              error: const FormatException('bad json'),
            ),
          ),
          isA<SerializationFailure>(),
        );
        expect(
          ErrorMapper.toFailure(const FormatException('bad json')),
          isA<SerializationFailure>(),
        );
        expect(
          ErrorMapper.toFailure(StateError('unexpected')),
          isA<UnknownFailure>(),
        );
      },
    );
  });

  group('SafeLoggingInterceptor redaction', () {
    test('redacts sensitive fields recursively', () {
      final redacted =
          SafeLoggingInterceptor.redactValue({
                'Authorization': 'Bearer abc',
                'email': 'user@kiit.ac.in',
                'password': 'Password1!',
                'newPassword': 'Password2!',
                'token': 'jwt',
                'refreshToken': 'rt',
                'idToken': 'gid',
                'fcmToken': 'fcm',
                'otp': '123456',
                'nested': {'token': 'inner'},
              })
              as Map;

      expect(redacted['Authorization'], '***REDACTED***');
      expect(redacted['password'], '***REDACTED***');
      expect(redacted['newPassword'], '***REDACTED***');
      expect(redacted['token'], '***REDACTED***');
      expect(redacted['refreshToken'], '***REDACTED***');
      expect(redacted['idToken'], '***REDACTED***');
      expect(redacted['fcmToken'], '***REDACTED***');
      expect(redacted['otp'], '***REDACTED***');
      expect((redacted['nested'] as Map)['token'], '***REDACTED***');
      expect(redacted['email'], 'user@kiit.ac.in');
    });
  });
}

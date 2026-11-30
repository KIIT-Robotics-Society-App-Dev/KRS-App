import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:krs_app/core/config/app_config.dart';
import 'package:krs_app/core/constants/api_endpoints.dart';
import 'package:krs_app/core/di/injection_container.dart';
import 'package:krs_app/core/network/dio_client.dart';
import 'package:krs_app/core/network/session_manager.dart';
import 'package:krs_app/core/services/notification_service.dart';
import 'package:krs_app/core/storage/local_cache.dart';
import 'package:krs_app/core/storage/token_storage.dart';
import 'package:krs_app/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:krs_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:krs_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:krs_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:krs_app/main.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestTokenStorage implements TokenStorage {
  String? access;
  String? refresh;

  @override
  Future<void> clearTokens() async {
    access = null;
    refresh = null;
  }

  @override
  Future<String?> getAccessToken() async => access;

  @override
  Future<String?> getRefreshToken() async => refresh;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    access = accessToken;
    if (refreshToken != null) refresh = refreshToken;
  }
}

class _MockNotificationService extends Mock implements NotificationService {}

class _MockHttpAdapter implements HttpClientAdapter {
  bool return401OnNoticesOnce = false;
  int refreshCalls = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    ResponseBody jsonResp(Object body, int code) => ResponseBody.fromString(
      jsonEncode(body),
      code,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

    if (options.path == ApiEndpoints.login) {
      return jsonResp({
        'token': 'jwt-initial',
        'refreshToken': 'refresh-initial',
        'user': {
          'id': 'u1',
          'name': 'Shivam Test',
          'email': 'shivam@kiit.ac.in',
          'designation': 'Member',
          'domain': 'App Development',
          'image': '',
          'status': 'active',
          'roll': '2205123',
          'phone': '9876543210',
          'branch': 'CSE',
          'year': '3rd',
        },
      }, 200);
    }

    if (options.path == ApiEndpoints.refreshToken) {
      refreshCalls++;
      return jsonResp({
        'token': 'jwt-refreshed',
        'refreshToken': 'refresh-2',
      }, 200);
    }

    if (options.path == ApiEndpoints.noticeView) {
      if (return401OnNoticesOnce &&
          options.headers['Authorization'] == 'Bearer jwt-initial') {
        return401OnNoticesOnce = false;
        return jsonResp({'message': 'Token expired'}, 401);
      }
      return jsonResp({
        'page': 1,
        'totalPages': 1,
        'totalNotices': 1,
        'notices': [
          {
            '_id': 'n1',
            'title': 'Integration Test Notice',
            'description': 'Fetched via DioClient',
            'uploadedAt': '2026-03-01T10:00:00Z',
          },
        ],
      }, 200);
    }

    return jsonResp({'message': 'Not found'}, 404);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    dotenv.testLoad(fileInput: 'GOOGLE_CLIENT_ID=test-client-id');
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('PonnamKarthik/fluttertoast'),
          (_) async => true,
        );
  });

  testWidgets(
    'End-to-end journey: startup -> login -> notices with 401 refresh -> profile -> session expiration',
    (tester) async {
      final tokenStorage = _TestTokenStorage();
      final adapter = _MockHttpAdapter()..return401OnNoticesOnce = true;
      final config = AppConfig(
        baseUrl: 'https://example.test',
        googleClientId: 'test-client-id',
      );

      await initDependencies(config: config);

      // Override infrastructure bindings with controlled test doubles.
      await sl.unregister<TokenStorage>();
      sl.registerSingleton<TokenStorage>(tokenStorage);

      final notificationService = _MockNotificationService();
      when(() => notificationService.getToken()).thenAnswer((_) async => 'fcm');
      when(() => notificationService.initialize()).thenAnswer((_) async {});
      await sl.unregister<NotificationService>();
      sl.registerSingleton<NotificationService>(notificationService);

      await sl.unregister<DioClient>();
      sl.registerSingleton<DioClient>(
        DioClient(
          config: config,
          tokenStorage: tokenStorage,
          sessionManager: sl<SessionManager>(),
          adapter: adapter,
          onClearSession: () => sl<LocalCache>().clearAll(),
        ),
      );

      await sl.unregister<AuthRemoteDataSource>();
      sl.registerSingleton<AuthRemoteDataSource>(
        AuthRemoteDataSourceImpl(sl<DioClient>().dio),
      );
      await sl.unregister<AuthLocalDataSource>();
      sl.registerSingleton<AuthLocalDataSource>(
        AuthLocalDataSourceImpl(
          tokenStorage: tokenStorage,
          localCache: sl<LocalCache>(),
        ),
      );
      await sl.unregister<AuthRepository>();
      sl.registerSingleton<AuthRepository>(
        AuthRepositoryImpl(
          remoteDataSource: sl<AuthRemoteDataSource>(),
          localDataSource: sl<AuthLocalDataSource>(),
          notificationService: notificationService,
          config: config,
        ),
      );

      await tester.pumpWidget(const KrsApp());
      // Wait for Splash animation & routing to LoginPage.
      await tester.pumpAndSettle(const Duration(seconds: 4));

      expect(find.text('Log In'), findsOneWidget);

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'shivam@kiit.ac.in');
      await tester.enterText(fields.at(1), 'Password1!');
      await tester.ensureVisible(find.text('Log In'));
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      // Member dashboard loaded
      expect(find.text('Welcome, Shivam!'), findsOneWidget);
      expect(find.text('My Attendance'), findsOneWidget);

      // Navigate to Notices tab (triggers 401 -> token refresh -> retry)
      final navTabs = find.descendant(
        of: find.byType(Row).last,
        matching: find.byType(InkWell),
      );
      await tester.tap(navTabs.at(1));
      await tester.pumpAndSettle();
      expect(adapter.refreshCalls, 1);
      expect(tokenStorage.access, 'jwt-refreshed');
      expect(find.text('Integration Test Notice'), findsOneWidget);

      // Simulate session expiration from interceptor -> navigates to LoginPage
      sl<SessionManager>().notifySessionExpired();
      await tester.pumpAndSettle();
      expect(find.text('Log In'), findsOneWidget);
    },
  );
}

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:krs_app/core/config/app_config.dart';
import 'package:krs_app/core/constants/api_endpoints.dart';
import 'package:krs_app/core/error/failures.dart';
import 'package:krs_app/core/network/dio_client.dart';
import 'package:krs_app/core/network/session_manager.dart';
import 'package:krs_app/core/services/notification_service.dart';
import 'package:krs_app/core/storage/local_cache.dart';
import 'package:krs_app/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:krs_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:krs_app/features/auth/data/models/auth_user_model.dart';
import 'package:krs_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:krs_app/features/auth/domain/entities/auth_user.dart';
import 'package:krs_app/features/auth/domain/usecases/auth_usecases.dart';
import 'package:krs_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/dio_client_interceptors_test.dart';

class MockNotificationService extends Mock implements NotificationService {}

class MockGoogleSignIn extends Mock implements GoogleSignIn {}

class MockGoogleSignInAccount extends Mock implements GoogleSignInAccount {}

class MockGoogleSignInAuthentication extends Mock
    implements GoogleSignInAuthentication {}

void main() {
  group('AuthUser & AuthUserModel', () {
    test('parses model JSON and computes roles and firstName', () {
      final user = AuthUserModel.fromJson({
        'id': 'u1',
        'name': 'Shivam Kumar',
        'email': 'shivam@kiit.ac.in',
        'designation': 'Admin',
        'domain': 'Operations',
        'image': '',
        'status': 'active',
        'roll': 2205001,
        'phone': 9876543210,
        'branch': 'CSE',
        'year': '3rd',
      });

      expect(user.id, 'u1');
      expect(user.firstName, 'Shivam');
      expect(user.roll, '2205001');
      expect(user.isAdmin, isTrue);
      expect(user.isSuperUser, isFalse);
      expect(user.isPrivilegedAdminOperationsUser, isTrue);

      const member = AuthUser(
        id: 'u2',
        name: '  ',
        email: 'm@kiit.ac.in',
        designation: 'Member',
        domain: 'Embedded',
        image: '',
        status: 'pending',
        roll: '1',
        phone: '2',
        branch: 'CSE',
        year: '1st',
      );
      expect(member.firstName, 'Guest');
      expect(member.isAdmin, isFalse);
      expect(member.isPrivilegedAdminOperationsUser, isFalse);
    });
  });

  group('AuthRepositoryImpl + Dio + LocalDataSource + AuthProvider', () {
    late InMemoryTokenStorage tokenStorage;
    late SessionManager sessionManager;
    late LocalCache localCache;
    late AuthLocalDataSourceImpl localDataSource;
    late MockNotificationService notificationService;
    late MockGoogleSignIn mockGoogleSignIn;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      tokenStorage = InMemoryTokenStorage();
      sessionManager = SessionManager();
      localCache = LocalCache(prefsProvider: SharedPreferences.getInstance);
      localDataSource = AuthLocalDataSourceImpl(
        tokenStorage: tokenStorage,
        localCache: localCache,
      );
      notificationService = MockNotificationService();
      mockGoogleSignIn = MockGoogleSignIn();

      when(
        () => notificationService.getToken(),
      ).thenAnswer((_) async => 'fcm-123');
      when(() => notificationService.initialize()).thenAnswer((_) async {});
      when(() => mockGoogleSignIn.signOut()).thenAnswer((_) async => null);
    });

    tearDown(() async {
      await sessionManager.dispose();
    });

    AuthRepositoryImpl buildRepo(AdapterHandler handler) {
      final client = DioClient(
        config: AppConfig(
          baseUrl: 'https://example.test',
          googleClientId: 'cid',
        ),
        tokenStorage: tokenStorage,
        sessionManager: sessionManager,
        adapter: FakeHttpClientAdapter(handler),
      );
      return AuthRepositoryImpl(
        remoteDataSource: AuthRemoteDataSourceImpl(client.dio),
        localDataSource: localDataSource,
        notificationService: notificationService,
        config: AppConfig(
          baseUrl: 'https://example.test',
          googleClientId: 'cid',
        ),
        googleSignIn: mockGoogleSignIn,
      );
    }

    test(
      'login saves tokens and user session and updates AuthProvider',
      () async {
        final repo = buildRepo((options, _, __) async {
          expect(options.path, ApiEndpoints.login);
          expect(options.headers['Authorization'], isNull);
          return jsonResponse({
            'token': 'jwt-token',
            'refreshToken': 'refresh-token',
            'user': {
              'id': 'u10',
              'name': 'Ada Lovelace',
              'email': 'ada@kiit.ac.in',
              'designation': 'Coordinator',
              'domain': 'App Development',
              'image': 'https://img',
              'status': 'active',
              'roll': '2205999',
              'phone': '9999999999',
              'branch': 'CSE',
              'year': '4th',
            },
          }, 200);
        });

        final provider = AuthProvider(
          loginUseCase: LoginUseCase(repo),
          signupUseCase: SignupUseCase(repo),
          googleSignInUseCase: GoogleSignInUseCase(repo),
          checkAuthStatusUseCase: CheckAuthStatusUseCase(repo),
          forgotPasswordUseCase: ForgotPasswordUseCase(repo),
          resetPasswordUseCase: ResetPasswordUseCase(repo),
          logoutUseCase: LogoutUseCase(repo),
          getCachedUserUseCase: GetCachedUserUseCase(repo),
        );

        final result = await provider.login(
          email: 'ada@kiit.ac.in',
          password: 'Password1!',
        );

        expect(result.isSuccess, isTrue);
        expect(tokenStorage.accessToken, 'jwt-token');
        expect(tokenStorage.refreshToken, 'refresh-token');
        expect(provider.currentUser?.isSuperUser, isTrue);
        expect((await localDataSource.getCachedUser())?.roll, '2205999');

        await provider.logout();
        expect(tokenStorage.accessToken, isNull);
        expect(provider.currentUser, isNull);
        expect(await localDataSource.getCachedUser(), isNull);
      },
    );

    test(
      'checkAuthStatus clears session on 401 and preserves error on network outage',
      () async {
        tokenStorage.accessToken = 'jwt-token';
        final offlineRepo = buildRepo((_, __, ___) async {
          throw DioException(
            requestOptions: RequestOptions(path: ApiEndpoints.dashboard),
            type: DioExceptionType.connectionError,
          );
        });

        final offlineResult = await CheckAuthStatusUseCase(offlineRepo)();
        expect(offlineResult.isFailure, isTrue);
        expect(offlineResult.failureOrNull, isA<NetworkFailure>());
        expect(tokenStorage.accessToken, 'jwt-token');

        final unauthorizedRepo = buildRepo(
          (_, __, ___) async => jsonResponse({'message': 'Expired'}, 401),
        );
        final unauthResult = await CheckAuthStatusUseCase(unauthorizedRepo)();
        expect(unauthResult.isSuccess, isTrue);
        expect(unauthResult.dataOrNull, isNull);
        expect(tokenStorage.accessToken, isNull);
      },
    );

    test('googleSignIn handles cancellation and success flows', () async {
      when(() => mockGoogleSignIn.signIn()).thenAnswer((_) async => null);
      final cancelRepo = buildRepo((_, __, ___) async => jsonResponse({}, 200));
      final cancelResult = await GoogleSignInUseCase(cancelRepo)();
      expect(cancelResult.failureOrNull, isA<CancelledFailure>());

      final mockAccount = MockGoogleSignInAccount();
      final mockAuth = MockGoogleSignInAuthentication();
      when(
        () => mockGoogleSignIn.signIn(),
      ).thenAnswer((_) async => mockAccount);
      when(() => mockAccount.authentication).thenAnswer((_) async => mockAuth);
      when(() => mockAuth.idToken).thenReturn('google-id-token');

      final successRepo = buildRepo((options, _, __) async {
        expect(options.path, ApiEndpoints.googleLogin);
        return jsonResponse({
          'token': 'google-jwt',
          'user': {
            'id': 'g1',
            'name': 'Grace Hopper',
            'email': 'grace@kiit.ac.in',
            'designation': 'Member',
            'status': 'active',
          },
        }, 200);
      });

      final successResult = await GoogleSignInUseCase(successRepo)();
      expect(successResult.isSuccess, isTrue);
      expect(tokenStorage.accessToken, 'google-jwt');
    });

    test('signup stores session when token and user returned', () async {
      final repo = buildRepo((options, _, __) async {
        expect(options.path, ApiEndpoints.signup);
        return jsonResponse({
          'token': 'signup-jwt',
          'user': {
            'id': 's1',
            'name': 'Alan Turing',
            'email': 'alan@kiit.ac.in',
            'designation': 'Member',
            'status': 'pending',
          },
        }, 201);
      });

      final result = await SignupUseCase(repo)(
        name: 'Alan Turing',
        email: 'alan@kiit.ac.in',
        domain: 'Machine Learning',
        roll: '2205123',
        phone: '9876543210',
        branch: 'CSE',
        year: '2nd',
        password: 'Password1!',
      );
      expect(result.isSuccess, isTrue);
      expect(tokenStorage.accessToken, 'signup-jwt');
    });
  });
}

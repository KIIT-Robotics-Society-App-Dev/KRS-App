import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/services/notification_service.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required NotificationService notificationService,
    required AppConfig config,
    GoogleSignIn? googleSignIn,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource,
       _notificationService = notificationService,
       _config = config,
       _googleSignIn = googleSignIn;

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final NotificationService _notificationService;
  final AppConfig _config;
  GoogleSignIn? _googleSignIn;

  GoogleSignIn get _googleClient =>
      _googleSignIn ??= GoogleSignIn(
        scopes: const <String>['email', 'profile', 'openid'],
        serverClientId:
            _config.googleClientId.isEmpty ? null : _config.googleClientId,
      );

  @override
  Future<Result<AuthUser>> login({
    required String email,
    required String password,
  }) async {
    try {
      final fcmToken = await _notificationService.getToken();
      final response = await _remoteDataSource.login(
        email: email,
        password: password,
        fcmToken: fcmToken,
      );
      if (response.token == null || response.user == null) {
        return const ErrorResult(UnauthorizedFailure('Invalid Credentials'));
      }
      await _localDataSource.saveSession(
        accessToken: response.token,
        refreshToken: response.refreshToken,
        user: response.user!,
      );
      await _notificationService.initialize();
      return Success(response.user!);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<String>> signup({
    required String name,
    required String email,
    required String domain,
    required String roll,
    required String phone,
    required String branch,
    required String year,
    required String password,
  }) async {
    try {
      final fcmToken = await _notificationService.getToken();
      final response = await _remoteDataSource.signup(
        name: name,
        email: email,
        domain: domain,
        roll: roll,
        phone: phone,
        branch: branch,
        year: year,
        password: password,
        fcmToken: fcmToken,
      );
      if (response.token != null && response.user != null) {
        await _localDataSource.saveSession(
          accessToken: response.token,
          refreshToken: response.refreshToken,
          user: response.user!,
        );
      }
      await _notificationService.initialize();
      return const Success(
        'Your Account has been successfully created. Please Proceed to login.',
      );
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<AuthUser>> signInWithGoogle() async {
    try {
      await _googleClient.signOut();
      final googleUser = await _googleClient.signIn();
      if (googleUser == null) {
        return const ErrorResult(CancelledFailure('Google Sign-In cancelled'));
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null || idToken.isEmpty) {
        return const ErrorResult(
          UnauthorizedFailure('Failed to get Google ID token'),
        );
      }

      final fcmToken = await _notificationService.getToken();
      final response = await _remoteDataSource.googleLogin(
        idToken: idToken,
        fcmToken: fcmToken,
      );
      if (response.token == null || response.user == null) {
        await _safeGoogleSignOut();
        return const ErrorResult(UnauthorizedFailure('Google Sign-In failed'));
      }

      await _localDataSource.saveSession(
        accessToken: response.token,
        refreshToken: response.refreshToken,
        user: response.user!,
      );
      await _notificationService.initialize();
      return Success(response.user!);
    } catch (e) {
      await _safeGoogleSignOut();
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<AuthUser?>> checkAuthStatus() async {
    try {
      final token = await _localDataSource.getAccessToken();
      if (token == null || token.isEmpty) {
        return const Success(null);
      }

      final cached = await _localDataSource.getCachedUser();
      final user = await _remoteDataSource.fetchDashboardUser(
        fallbackId: cached?.id,
      );
      await _localDataSource.saveUser(user);
      return Success(user);
    } catch (e) {
      final failure = ErrorMapper.toFailure(e);
      if (failure is UnauthorizedFailure || failure is ForbiddenFailure) {
        await _localDataSource.clearSession();
        return const Success(null);
      }
      return ErrorResult(failure);
    }
  }

  @override
  Future<Result<String>> forgotPassword({required String email}) async {
    try {
      final message = await _remoteDataSource.forgotPassword(email: email);
      return Success(message);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<String>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final message = await _remoteDataSource.resetPassword(
        email: email,
        otp: otp,
        newPassword: newPassword,
      );
      return Success(message);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _localDataSource.clearSession();
      await _safeGoogleSignOut();
      return const Success(null);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<AuthUser?> getCachedUser() => _localDataSource.getCachedUser();

  Future<void> _safeGoogleSignOut() async {
    try {
      await _googleClient.signOut();
    } catch (_) {
      // Ignore sign-out errors if user was not signed in via Google.
    }
  }
}

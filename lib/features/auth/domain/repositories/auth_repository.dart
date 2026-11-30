import '../../../../core/error/result.dart';
import '../entities/auth_user.dart';

/// Contract for authentication, session validation, and account recovery.
abstract interface class AuthRepository {
  Future<Result<AuthUser>> login({
    required String email,
    required String password,
  });

  Future<Result<String>> signup({
    required String name,
    required String email,
    required String domain,
    required String roll,
    required String phone,
    required String branch,
    required String year,
    required String password,
  });

  Future<Result<AuthUser>> signInWithGoogle();

  Future<Result<AuthUser?>> checkAuthStatus();

  Future<Result<String>> forgotPassword({required String email});

  Future<Result<String>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });

  Future<Result<void>> logout();

  Future<AuthUser?> getCachedUser();
}

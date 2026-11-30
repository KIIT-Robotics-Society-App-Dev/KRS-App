import 'dart:async';

import 'package:krs_app/core/error/failures.dart';
import 'package:krs_app/core/error/result.dart';
import 'package:krs_app/features/auth/domain/entities/auth_user.dart';
import 'package:krs_app/features/auth/domain/repositories/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  Completer<Result<String>>? pendingForgotPassword;
  bool otpSucceeds = true;
  int otpRequests = 0;
  String? resetEmail;
  String? resetOtp;
  String? resetPasswordValue;

  AuthUser? userToReturn;
  AuthUser? cachedUser;
  Result<AuthUser>? loginResult;
  Result<AuthUser>? googleResult;
  Result<AuthUser?>? statusResult;

  @override
  Future<Result<String>> forgotPassword({required String email}) async {
    otpRequests++;
    if (pendingForgotPassword != null) {
      return pendingForgotPassword!.future;
    }
    return otpSucceeds
        ? const Success('OTP response')
        : const ErrorResult(ValidationFailure('OTP failed'));
  }

  @override
  Future<Result<String>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    resetEmail = email;
    resetOtp = otp;
    resetPasswordValue = newPassword;
    return const Success('Password reset');
  }

  @override
  Future<Result<AuthUser>> login({
    required String email,
    required String password,
  }) async {
    return loginResult ??
        const ErrorResult(UnauthorizedFailure('Invalid Credentials'));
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
    return const Success(
      'Your Account has been successfully created. Please Proceed to login.',
    );
  }

  @override
  Future<Result<AuthUser>> signInWithGoogle() async {
    return googleResult ??
        const ErrorResult(CancelledFailure('Google Sign-In cancelled'));
  }

  @override
  Future<Result<AuthUser?>> checkAuthStatus() async {
    return statusResult ?? Success(userToReturn);
  }

  @override
  Future<Result<void>> logout() async {
    cachedUser = null;
    return const Success(null);
  }

  @override
  Future<AuthUser?> getCachedUser() async => cachedUser;
}

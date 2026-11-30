import '../../../../core/error/result.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthUser>> call({
    required String email,
    required String password,
  }) {
    return _repository.login(email: email, password: password);
  }
}

class SignupUseCase {
  const SignupUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<String>> call({
    required String name,
    required String email,
    required String domain,
    required String roll,
    required String phone,
    required String branch,
    required String year,
    required String password,
  }) {
    return _repository.signup(
      name: name,
      email: email,
      domain: domain,
      roll: roll,
      phone: phone,
      branch: branch,
      year: year,
      password: password,
    );
  }
}

class GoogleSignInUseCase {
  const GoogleSignInUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthUser>> call() => _repository.signInWithGoogle();
}

class CheckAuthStatusUseCase {
  const CheckAuthStatusUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthUser?>> call() => _repository.checkAuthStatus();
}

class ForgotPasswordUseCase {
  const ForgotPasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<String>> call({required String email}) {
    return _repository.forgotPassword(email: email);
  }
}

class ResetPasswordUseCase {
  const ResetPasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<String>> call({
    required String email,
    required String otp,
    required String newPassword,
  }) {
    return _repository.resetPassword(
      email: email,
      otp: otp,
      newPassword: newPassword,
    );
  }
}

class LogoutUseCase {
  const LogoutUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call() => _repository.logout();
}

class GetCachedUserUseCase {
  const GetCachedUserUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthUser?> call() => _repository.getCachedUser();
}

import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/usecases/auth_usecases.dart';

class AuthProvider with ChangeNotifier {
  AuthProvider({
    required LoginUseCase loginUseCase,
    required SignupUseCase signupUseCase,
    required GoogleSignInUseCase googleSignInUseCase,
    required CheckAuthStatusUseCase checkAuthStatusUseCase,
    required ForgotPasswordUseCase forgotPasswordUseCase,
    required ResetPasswordUseCase resetPasswordUseCase,
    required LogoutUseCase logoutUseCase,
    required GetCachedUserUseCase getCachedUserUseCase,
  }) : _loginUseCase = loginUseCase,
       _signupUseCase = signupUseCase,
       _googleSignInUseCase = googleSignInUseCase,
       _checkAuthStatusUseCase = checkAuthStatusUseCase,
       _forgotPasswordUseCase = forgotPasswordUseCase,
       _resetPasswordUseCase = resetPasswordUseCase,
       _logoutUseCase = logoutUseCase,
       _getCachedUserUseCase = getCachedUserUseCase;

  final LoginUseCase _loginUseCase;
  final SignupUseCase _signupUseCase;
  final GoogleSignInUseCase _googleSignInUseCase;
  final CheckAuthStatusUseCase _checkAuthStatusUseCase;
  final ForgotPasswordUseCase _forgotPasswordUseCase;
  final ResetPasswordUseCase _resetPasswordUseCase;
  final LogoutUseCase _logoutUseCase;
  final GetCachedUserUseCase _getCachedUserUseCase;

  AuthUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  AuthUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<Result<AuthUser>> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    final result = await _loginUseCase(email: email, password: password);
    result.fold(
      onFailure: (failure) => _errorMessage = failure.message,
      onSuccess: (user) {
        _currentUser = user;
        _errorMessage = null;
      },
    );
    _setLoading(false);
    return result;
  }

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
    _setLoading(true);
    final result = await _signupUseCase(
      name: name,
      email: email,
      domain: domain,
      roll: roll,
      phone: phone,
      branch: branch,
      year: year,
      password: password,
    );
    result.fold(
      onFailure: (failure) => _errorMessage = failure.message,
      onSuccess: (_) => _errorMessage = null,
    );
    _setLoading(false);
    return result;
  }

  Future<Result<AuthUser>> signInWithGoogle() async {
    _setLoading(true);
    final result = await _googleSignInUseCase();
    result.fold(
      onFailure: (failure) => _errorMessage = failure.message,
      onSuccess: (user) {
        _currentUser = user;
        _errorMessage = null;
      },
    );
    _setLoading(false);
    return result;
  }

  Future<Result<AuthUser?>> checkAuthStatus() async {
    final result = await _checkAuthStatusUseCase();
    result.fold(
      onFailure: (failure) {
        if (failure is UnauthorizedFailure) {
          _currentUser = null;
        }
        _errorMessage = failure.message;
      },
      onSuccess: (user) {
        _currentUser = user;
        _errorMessage = null;
      },
    );
    _safeNotify();
    return result;
  }

  Future<Result<String>> forgotPassword({required String email}) async {
    final result = await _forgotPasswordUseCase(email: email);
    result.fold(
      onFailure: (failure) => _errorMessage = failure.message,
      onSuccess: (_) => _errorMessage = null,
    );
    return result;
  }

  Future<Result<String>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final result = await _resetPasswordUseCase(
      email: email,
      otp: otp,
      newPassword: newPassword,
    );
    result.fold(
      onFailure: (failure) => _errorMessage = failure.message,
      onSuccess: (_) => _errorMessage = null,
    );
    return result;
  }

  Future<void> logout() async {
    await _logoutUseCase();
    _currentUser = null;
    _errorMessage = null;
    _safeNotify();
  }

  Future<AuthUser?> loadCachedUser() async {
    _currentUser = await _getCachedUserUseCase();
    _safeNotify();
    return _currentUser;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    _safeNotify();
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

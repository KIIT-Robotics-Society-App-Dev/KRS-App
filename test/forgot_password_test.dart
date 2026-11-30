import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/error/error_mapper.dart';
import 'package:krs_app/core/error/failures.dart';
import 'package:krs_app/core/widgets/app_loader.dart';
import 'package:krs_app/features/auth/domain/usecases/auth_usecases.dart';
import 'package:krs_app/features/auth/presentation/pages/login_page.dart';
import 'package:krs_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'helpers/fake_auth_repository.dart';

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'GOOGLE_CLIENT_ID=test-client-id');
  });

  group('ErrorMapper auth error mapping', () {
    test('maps 400 JSON message into ValidationFailure', () {
      final exception = ErrorMapper.mapStatusCode(400, 'Invalid OTP');
      final failure = ErrorMapper.toFailure(exception);
      expect(failure, isA<ValidationFailure>());
      expect(failure.message, 'Invalid OTP');
    });

    test('sanitizes HTML 502 error page into ServerFailure', () {
      final exception = ErrorMapper.mapStatusCode(
        502,
        '<html>502 Bad Gateway</html>',
      );
      final failure = ErrorMapper.toFailure(exception);
      expect(failure, isA<ServerFailure>());
      expect(failure.message, 'Server error. Please try again later.');
    });

    test('maps Dio timeout to TimeoutFailure', () {
      final dioErr = DioException(
        requestOptions: RequestOptions(path: '/api/auth/forgot-password'),
        type: DioExceptionType.receiveTimeout,
      );
      expect(ErrorMapper.toFailure(dioErr), isA<TimeoutFailure>());
    });
  });

  group('LoginPage Forgot Password UI', () {
    testWidgets('opens and closes Forgot Password bottom sheet cleanly', (
      tester,
    ) async {
      final repo = FakeAuthRepository();
      final authProvider = AuthProvider(
        loginUseCase: LoginUseCase(repo),
        signupUseCase: SignupUseCase(repo),
        googleSignInUseCase: GoogleSignInUseCase(repo),
        checkAuthStatusUseCase: CheckAuthStatusUseCase(repo),
        forgotPasswordUseCase: ForgotPasswordUseCase(repo),
        resetPasswordUseCase: ResetPasswordUseCase(repo),
        logoutUseCase: LogoutUseCase(repo),
        getCachedUserUseCase: GetCachedUserUseCase(repo),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => LoaderProvider()),
            ChangeNotifierProvider.value(value: authProvider),
          ],
          child: const MaterialApp(home: LoginPage()),
        ),
      );

      final forgotBtn = find.text('Forgot Password?');
      expect(forgotBtn, findsOneWidget);

      await tester.ensureVisible(forgotBtn);
      await tester.tap(forgotBtn);
      await tester.pumpAndSettle();

      expect(find.text('Forgot Password'), findsOneWidget);
      expect(find.text('Send OTP'), findsOneWidget);
      expect(
        find.text(
          'Enter your registered email address to receive a 6-digit OTP code.',
        ),
        findsOneWidget,
      );

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.text('Send OTP'), findsNothing);
    });
  });
}

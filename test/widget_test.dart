import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/widgets/app_loader.dart';
import 'package:krs_app/features/auth/domain/usecases/auth_usecases.dart';
import 'package:krs_app/features/auth/presentation/pages/login_page.dart';
import 'package:krs_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'helpers/fake_auth_repository.dart';

void main() {
  testWidgets('login hides the password and exposes account recovery', (
    tester,
  ) async {
    dotenv.testLoad(fileInput: 'GOOGLE_CLIENT_ID=test-client-id');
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

    final fields =
        tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields.length, 2);
    expect(fields[0].obscureText, isFalse);
    expect(fields[1].obscureText, isTrue);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
  });
}

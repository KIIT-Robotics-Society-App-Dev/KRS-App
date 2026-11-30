import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/error/result.dart';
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

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('PonnamKarthik/fluttertoast'),
          (_) async => true,
        );
  });

  Future<LoaderProvider> openSheet(
    WidgetTester tester,
    FakeAuthRepository repo, {
    GlobalKey<NavigatorState>? navigatorKey,
  }) async {
    final loader = LoaderProvider();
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
          ChangeNotifierProvider.value(value: loader),
          ChangeNotifierProvider.value(value: authProvider),
        ],
        child: MaterialApp(
          navigatorKey: navigatorKey,
          home: LoginPage(authProvider: authProvider),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Forgot Password?'));
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    return loader;
  }

  Finder sheetFields() => find.descendant(
    of: find.byType(BottomSheet),
    matching: find.byType(TextField),
  );

  testWidgets('reset preserves the password and closes after success', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    final loader = await openSheet(tester, repo);

    await tester.enterText(sheetFields().first, ' member@example.com ');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();

    expect(find.text('Reset Password'), findsOneWidget);
    await tester.enterText(sheetFields().at(0), '123456');
    await tester.enterText(sheetFields().at(1), ' NewPassword1! ');
    await tester.ensureVisible(find.text('Submit'));
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(repo.resetEmail, 'member@example.com');
    expect(repo.resetOtp, '123456');
    expect(repo.resetPasswordValue, ' NewPassword1! ');
    expect(find.byType(BottomSheet), findsNothing);
    expect(loader.isLoading, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed OTP request leaves the form available for retry', (
    tester,
  ) async {
    final repo = FakeAuthRepository()..otpSucceeds = false;
    final loader = await openSheet(tester, repo);

    await tester.enterText(sheetFields().first, 'member@example.com');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();

    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('Reset Password'), findsNothing);
    expect(loader.isLoading, isFalse);

    repo.otpSucceeds = true;
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();

    expect(repo.otpRequests, 2);
    expect(find.text('Reset Password'), findsOneWidget);
  });

  testWidgets('dismissing during a request clears the loader safely', (
    tester,
  ) async {
    final repo =
        FakeAuthRepository()
          ..pendingForgotPassword = Completer<Result<String>>();
    final navigatorKey = GlobalKey<NavigatorState>();
    final loader = await openSheet(tester, repo, navigatorKey: navigatorKey);

    await tester.enterText(sheetFields().first, 'member@example.com');
    await tester.tap(find.text('Send OTP'));
    await tester.pump();
    expect(loader.isLoading, isTrue);

    final sendButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Send OTP'),
    );
    expect(sendButton.onPressed, isNull);

    navigatorKey.currentState!.pop();
    await tester.pump(const Duration(seconds: 1));
    repo.pendingForgotPassword!.complete(const Success('OTP sent'));
    await tester.pumpAndSettle();

    expect(loader.isLoading, isFalse);
    expect(find.byType(BottomSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reset fields remain reachable with keyboard on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    final repo = FakeAuthRepository();
    await openSheet(tester, repo);

    await tester.enterText(sheetFields().first, 'member@example.com');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.enterText(sheetFields().at(0), '123456');
    await tester.enterText(sheetFields().at(1), 'Password1!');
    await tester.ensureVisible(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(
      tester.getBottomRight(find.text('Submit')).dy,
      lessThanOrEqualTo(268),
    );
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(repo.resetPasswordValue, 'Password1!');
    expect(tester.takeException(), isNull);
  });
}

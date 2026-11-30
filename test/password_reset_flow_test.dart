import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/providers/loader.dart';
import 'package:krs_app/providers/textdecorator.dart';
import 'package:krs_app/screens/loginsc.dart';
import 'package:krs_app/services/auth.dart';
import 'package:provider/provider.dart';

class FakeAuthService extends AuthService {
  Completer<Map<String, dynamic>>? pendingOtp;
  bool otpSucceeds = true;
  int otpRequests = 0;
  String? resetEmail;
  String? resetOtp;
  String? resetPasswordValue;

  @override
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    otpRequests++;
    return pendingOtp?.future ??
        {'success': otpSucceeds, 'message': 'OTP response'};
  }

  @override
  Future<Map<String, dynamic>> resetPassword(
    String email,
    String otp,
    String newPassword,
  ) async {
    resetEmail = email;
    resetOtp = otp;
    resetPasswordValue = newPassword;
    return {'success': true, 'message': 'Password reset'};
  }
}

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
    FakeAuthService auth, {
    GlobalKey<NavigatorState>? navigatorKey,
  }) async {
    final loader = LoaderProvider();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => OutlinedTextProvider()),
          ChangeNotifierProvider.value(value: loader),
        ],
        child: MaterialApp(
          navigatorKey: navigatorKey,
          home: LoginScreen(authService: auth),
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
    final auth = FakeAuthService();
    final loader = await openSheet(tester, auth);
    await tester.enterText(sheetFields().first, ' member@example.com ');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    expect(find.text('Reset Password'), findsOneWidget);
    await tester.enterText(sheetFields().at(0), '123456');
    await tester.enterText(sheetFields().at(1), ' NewPassword1! ');
    await tester.ensureVisible(find.text('Submit'));
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(auth.resetEmail, 'member@example.com');
    expect(auth.resetOtp, '123456');
    expect(auth.resetPasswordValue, ' NewPassword1! ');
    expect(find.byType(BottomSheet), findsNothing);
    expect(loader.isLoading, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed OTP request leaves the form available for retry', (
    tester,
  ) async {
    final auth = FakeAuthService()..otpSucceeds = false;
    final loader = await openSheet(tester, auth);
    await tester.enterText(sheetFields().first, 'member@example.com');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('Reset Password'), findsNothing);
    expect(loader.isLoading, isFalse);
    auth.otpSucceeds = true;
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    expect(auth.otpRequests, 2);
    expect(find.text('Reset Password'), findsOneWidget);
  });

  testWidgets('dismissing during a request clears the loader safely', (
    tester,
  ) async {
    final auth =
        FakeAuthService()..pendingOtp = Completer<Map<String, dynamic>>();
    final navigatorKey = GlobalKey<NavigatorState>();
    final loader = await openSheet(tester, auth, navigatorKey: navigatorKey);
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
    auth.pendingOtp!.complete({'success': true, 'message': 'OTP sent'});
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
    final auth = FakeAuthService();
    await openSheet(tester, auth);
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
    expect(auth.resetPasswordValue, 'Password1!');
    expect(tester.takeException(), isNull);
  });
}

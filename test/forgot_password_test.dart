import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:krs_app/providers/loader.dart';
import 'package:krs_app/providers/textdecorator.dart';
import 'package:krs_app/screens/loginsc.dart';
import 'package:krs_app/services/auth.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'GOOGLE_CLIENT_ID=test-client-id');
  });

  group('AuthService.parseAuthMessageResponse', () {
    late AuthService authService;

    setUp(() {
      authService = AuthService();
    });

    test('returns success true and message on 200 JSON response', () {
      final response = http.Response(
        jsonEncode({'message': 'OTP sent to email'}),
        200,
      );

      final result = authService.parseAuthMessageResponse(response);

      expect(result['success'], isTrue);
      expect(result['message'], 'OTP sent to email');
    });

    test('returns success false and backend message on error JSON response', () {
      final response = http.Response(
        jsonEncode({'message': 'Invalid OTP'}),
        400,
      );

      final result = authService.parseAuthMessageResponse(response);

      expect(result['success'], isFalse);
      expect(result['message'], 'Invalid OTP');
    });

    test('handles non-JSON error responses gracefully without throwing', () {
      final response = http.Response('<html>502 Bad Gateway</html>', 502);

      final result = authService.parseAuthMessageResponse(response);

      expect(result['success'], isFalse);
      expect(result['message'], 'An error occurred (502).');
    });

    test('handles empty 200 response body gracefully', () {
      final response = http.Response('', 200);

      final result = authService.parseAuthMessageResponse(response);

      expect(result['success'], isTrue);
      expect(result['message'], 'Success.');
    });
  });

  group('LoginScreen Forgot Password UI', () {
    testWidgets('opens and closes Forgot Password bottom sheet cleanly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => OutlinedTextProvider()),
            ChangeNotifierProvider(create: (_) => LoaderProvider()),
          ],
          child: const MaterialApp(home: LoginScreen()),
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

      // Dismiss bottom sheet to verify TextEditingControllers dispose cleanly
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.text('Send OTP'), findsNothing);
    });
  });
}

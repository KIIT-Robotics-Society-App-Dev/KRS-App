import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/providers/textdecorator.dart';
import 'package:krs_app/screens/loginsc.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('login hides the password and exposes account recovery', (
    tester,
  ) async {
    dotenv.testLoad(fileInput: 'GOOGLE_CLIENT_ID=test-client-id');
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => OutlinedTextProvider(),
        child: const MaterialApp(home: LoginScreen()),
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

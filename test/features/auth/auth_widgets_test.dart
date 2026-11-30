import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/error/failures.dart';
import 'package:krs_app/core/error/result.dart';
import 'package:krs_app/core/routing/app_routes.dart';
import 'package:krs_app/core/widgets/app_loader.dart';
import 'package:krs_app/features/auth/domain/entities/auth_user.dart';
import 'package:krs_app/features/auth/domain/usecases/auth_usecases.dart';
import 'package:krs_app/features/auth/presentation/pages/login_page.dart';
import 'package:krs_app/features/auth/presentation/pages/signup_details_page.dart';
import 'package:krs_app/features/auth/presentation/pages/signup_page.dart';
import 'package:krs_app/features/auth/presentation/pages/splash_page.dart';
import 'package:krs_app/features/auth/presentation/pages/waiting_page.dart';
import 'package:krs_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../helpers/fake_auth_repository.dart';

AuthProvider buildAuthProvider(FakeAuthRepository repo) {
  return AuthProvider(
    loginUseCase: LoginUseCase(repo),
    signupUseCase: SignupUseCase(repo),
    googleSignInUseCase: GoogleSignInUseCase(repo),
    checkAuthStatusUseCase: CheckAuthStatusUseCase(repo),
    forgotPasswordUseCase: ForgotPasswordUseCase(repo),
    resetPasswordUseCase: ResetPasswordUseCase(repo),
    logoutUseCase: LogoutUseCase(repo),
    getCachedUserUseCase: GetCachedUserUseCase(repo),
  );
}

const AuthUser activeAdminUser = AuthUser(
  id: 'a1',
  name: 'Shivam Admin',
  email: 'shivam@kiit.ac.in',
  designation: 'Coordinator',
  domain: 'Operations',
  image: '',
  status: 'active',
  roll: '2205001',
  phone: '9876543210',
  branch: 'CSE',
  year: '4th',
);

const AuthUser pendingMemberUser = AuthUser(
  id: 'p1',
  name: 'Pending User',
  email: 'pending@kiit.ac.in',
  designation: 'Member',
  domain: 'Embedded',
  image: '',
  status: 'pending',
  roll: '2205002',
  phone: '9876543211',
  branch: 'CSE',
  year: '2nd',
);

void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('PonnamKarthik/fluttertoast'),
          (_) async => true,
        );
  });

  testWidgets('LoginPage navigates to admin-main when active admin logs in', (
    tester,
  ) async {
    final repo =
        FakeAuthRepository()..loginResult = const Success(activeAdminUser);
    final authProvider = buildAuthProvider(repo);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LoaderProvider()),
          ChangeNotifierProvider.value(value: authProvider),
        ],
        child: MaterialApp(
          home: const LoginPage(),
          routes: {
            AppRoutes.adminMain:
                (_) => const Scaffold(body: Text('ADMIN_HOME')),
            AppRoutes.main: (_) => const Scaffold(body: Text('USER_HOME')),
            AppRoutes.waiting: (_) => const Scaffold(body: Text('WAITING')),
            AppRoutes.signup: (_) => const SignUpPage(),
          },
        ),
      ),
    );

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'shivam@kiit.ac.in');
    await tester.enterText(fields.at(1), 'Password1!');
    await tester.ensureVisible(find.text('Log In'));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    expect(find.text('ADMIN_HOME'), findsOneWidget);
  });

  testWidgets('SplashPage routes to waiting for pending user', (tester) async {
    final repo =
        FakeAuthRepository()..statusResult = const Success(pendingMemberUser);
    final authProvider = buildAuthProvider(repo);

    await tester.pumpWidget(
      MultiProvider(
        providers: [ChangeNotifierProvider.value(value: authProvider)],
        child: MaterialApp(
          home: const SplashPage(animationDuration: Duration(milliseconds: 20)),
          routes: {
            AppRoutes.waiting:
                (_) => const Scaffold(body: Text('WAITING_PAGE')),
            AppRoutes.login: (_) => const Scaffold(body: Text('LOGIN_PAGE')),
          },
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('WAITING_PAGE'), findsOneWidget);
  });

  testWidgets(
    'SignUpPage validates university email and navigates to details',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SignUpPage()));

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '2205123@kiit.ac.in');
      await tester.enterText(fields.at(1), 'StrongPass1!');
      await tester.enterText(fields.at(2), 'StrongPass1!');

      await tester.ensureVisible(find.text('Sign Up'));
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      expect(find.text('Complete Your Profile'), findsOneWidget);
    },
  );

  testWidgets(
    'SignUpDetailsPage shows form validation errors on empty submit',
    (tester) async {
      final repo = FakeAuthRepository();
      final authProvider = buildAuthProvider(repo);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => LoaderProvider()),
            ChangeNotifierProvider.value(value: authProvider),
          ],
          child: const MaterialApp(
            home: SignUpDetailsPage(
              email: '2205123@kiit.ac.in',
              pass: 'StrongPass1!',
            ),
          ),
        ),
      );

      await tester.ensureVisible(find.text('Submit'));
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your name'), findsOneWidget);
      expect(find.text('Please enter your roll number'), findsOneWidget);
      expect(find.text('Please enter your phone number'), findsOneWidget);
    },
  );

  testWidgets(
    'WaitingPage stays on waiting on transient network error and logs out cleanly',
    (tester) async {
      final repo =
          FakeAuthRepository()
            ..statusResult = const ErrorResult(NetworkFailure('No internet'));
      final authProvider = buildAuthProvider(repo);

      await tester.pumpWidget(
        MultiProvider(
          providers: [ChangeNotifierProvider.value(value: authProvider)],
          child: MaterialApp(
            home: const WaitingPage(pollInterval: Duration(seconds: 30)),
            routes: {
              AppRoutes.login: (_) => const Scaffold(body: Text('LOGIN_ROUTE')),
            },
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Waiting for Approval'), findsOneWidget);

      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();
      expect(find.text('LOGIN_ROUTE'), findsOneWidget);
    },
  );
}

import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/di/injection_container.dart';
import 'core/network/session_manager.dart';
import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_loader.dart';
import 'features/attendance/presentation/pages/attendance_gateway_page.dart';
import 'features/attendance/presentation/pages/attendance_home_page.dart';
import 'features/attendance/presentation/pages/attendance_marking_page.dart';
import 'features/attendance/presentation/pages/attendance_record_page.dart';
import 'features/attendance/presentation/providers/attendance_marking_provider.dart';
import 'features/attendance/presentation/providers/attendance_records_provider.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/signup_page.dart';
import 'features/auth/presentation/pages/splash_page.dart';
import 'features/auth/presentation/pages/waiting_page.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/dashboard/presentation/pages/admin_navbar_page.dart';
import 'features/dashboard/presentation/pages/dashboard_page.dart';
import 'features/dashboard/presentation/pages/main_navbar_page.dart';
import 'features/dashboard/presentation/providers/navigation_provider.dart';
import 'features/members/presentation/providers/member_management_provider.dart';
import 'features/mom/presentation/providers/mom_provider.dart';
import 'features/notices/presentation/pages/notices_page.dart';
import 'features/notices/presentation/providers/notice_provider.dart';
import 'features/notifications/presentation/providers/notification_provider.dart';
import 'features/profile/presentation/pages/profile_page.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load();
  } catch (_) {
    // Allow app startup with default config when .env is omitted in tests/CI.
  }
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await initDependencies();

  runApp(const KrsApp());
}

class KrsApp extends StatefulWidget {
  const KrsApp({super.key, this.navigatorKey});

  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  State<KrsApp> createState() => _KrsAppState();
}

class _KrsAppState extends State<KrsApp> {
  late final GlobalKey<NavigatorState> _navigatorKey =
      widget.navigatorKey ?? GlobalKey<NavigatorState>();
  StreamSubscription<void>? _sessionExpiredSub;

  @override
  void initState() {
    super.initState();
    _sessionExpiredSub = sl<SessionManager>().onSessionExpired.listen((_) {
      _navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.login,
        (_) => false,
      );
    });
  }

  @override
  void dispose() {
    _sessionExpiredSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LoaderProvider>(
          create: (_) => sl<LoaderProvider>(),
        ),
        ChangeNotifierProvider<AuthProvider>(create: (_) => sl<AuthProvider>()),
        ChangeNotifierProvider<NavigationProvider>(
          create: (_) => sl<NavigationProvider>(),
        ),
        ChangeNotifierProvider<AdminNavigationProvider>(
          create: (_) => sl<AdminNavigationProvider>(),
        ),
        ChangeNotifierProvider<AttendanceMarkingProvider>(
          create: (_) => sl<AttendanceMarkingProvider>(),
        ),
        ChangeNotifierProvider<AttendanceRecordsProvider>(
          create: (_) => sl<AttendanceRecordsProvider>(),
        ),
        ChangeNotifierProvider<MoMProvider>(create: (_) => sl<MoMProvider>()),
        ChangeNotifierProvider<MemberManagementProvider>(
          create: (_) => sl<MemberManagementProvider>(),
        ),
        ChangeNotifierProvider<NoticeProvider>(
          create: (_) => sl<NoticeProvider>(),
        ),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => sl<NotificationProvider>(),
        ),
      ],
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (_) => const SplashPage(),
          AppRoutes.main: (_) => const MainNavbarPage(),
          AppRoutes.adminMain: (_) => const AdminNavbarPage(),
          AppRoutes.signup: (_) => const SignUpPage(),
          AppRoutes.waiting: (_) => const WaitingPage(),
          AppRoutes.login: (_) => const LoginPage(),
          AppRoutes.profile: (_) => const ProfilePage(),
          AppRoutes.notices: (_) => const NoticesPage(),
          AppRoutes.attendanceHome: (_) => const AttendanceHomePage(),
          AppRoutes.attendanceMarking: (_) => const AttendanceMarkingPage(),
          AppRoutes.attendanceRecord: (_) => const AttendanceRecordsPage(),
          AppRoutes.attendanceGateway: (_) => const AttendanceGatewayPage(),
          AppRoutes.dashboard: (_) => const DashboardPage(),
        },
      ),
    );
  }
}

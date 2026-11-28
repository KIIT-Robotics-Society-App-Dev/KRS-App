import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:krs_app/providers/notice_provider.dart';
import 'package:krs_app/providers/notification_provider.dart';
import 'package:krs_app/screens/attendance/attendance_record.dart';
import 'package:krs_app/screens/dashboard.dart';
import 'package:krs_app/navbar.dart';
import 'package:krs_app/admin_navbar.dart';
import 'package:krs_app/providers/attendance_view_provider.dart';
import 'package:krs_app/providers/mom_provider.dart';
import 'package:krs_app/screens/notice/notices.dart';
import 'package:krs_app/screens/profile.dart';
import 'package:krs_app/providers/attendance_provider.dart';
import 'package:krs_app/providers/loader.dart';
import 'package:krs_app/providers/navprovider.dart';
import 'package:krs_app/providers/admin_nav_provider.dart';
import 'package:krs_app/providers/textdecorator.dart';
import 'package:krs_app/screens/attendance/attendance_home.dart';
import 'package:krs_app/screens/attendance/attendance_marking.dart';
import 'package:krs_app/screens/signup.dart';
import 'package:krs_app/screens/splash.dart';
import 'package:krs_app/screens/waiting.dart';
import 'package:provider/provider.dart';
import 'package:krs_app/screens/loginsc.dart';
import 'package:krs_app/providers/attendance_gateway_provider.dart';
import 'package:krs_app/providers/user_selection_provider.dart';
import 'package:krs_app/providers/user_attendance_provider.dart';
import 'package:krs_app/screens/attendance/attendance_gateway.dart';
import 'package:krs_app/providers/member_management_provider.dart';
import './firebase_options.dart';
import 'package:flutter/services.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Background try-catch block to handle duplicate instances
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    }
  } catch (e) {
    debugPrint("Background Firebase initialization bypassed: $e");
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  
  // Main try-catch block for full protection against [DEFAULT] already exists
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint("Main Firebase initialization bypassed or already exists: $e");
  }
  
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => OutlinedTextProvider()),
        ChangeNotifierProvider(create: (_) => LoaderProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => AdminNavigationProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceViewProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceGatewayProvider()),
        ChangeNotifierProvider(create: (_) => UserSelectionProvider()),
        ChangeNotifierProvider(create: (_) => UserAttendanceProvider()),
        ChangeNotifierProvider(create: (_) => MoMProvider()),
        ChangeNotifierProvider(create: (_) => MemberManagementProvider()),
        ChangeNotifierProvider(create: (_) => NoticeProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        fontFamily: 'Poppins',
        textSelectionTheme: const TextSelectionThemeData(cursorColor: Colors.black),
        scaffoldBackgroundColor: const Color(0xff040E1E),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFE5A122),
          elevation: 0,
        ),
      ),
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/main': (context) => Navbar(),
        '/admin-main': (context) => AdminNavbar(),
        '/signup': (context) => SignUp(),
        '/wait': (context) => Waiting(),
        '/login': (context) => LoginScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/notices': (context) => NoticeBoardPage(),
        '/attendance-home': (context) => AttendanceHomePage(),
        '/attendance-marking': (context) => AttendanceMarkingPage(),
        '/attendance-record': (context) => AttendanceRecordsPage(),
        '/attendance-gateway': (context) => AttendanceGatewayPage(),
        '/dashboard': (context) => const DashboardScreen(),
      },
    );
  }
}

//sirf main.dart ka code comment krke yaha rkha hu upar try catch block use kiya hu 

// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:krs_app/providers/notice_provider.dart';
// import 'package:krs_app/providers/notification_provider.dart';
// import 'package:krs_app/screens/attendance/attendance_record.dart';
// import 'package:krs_app/screens/dashboard.dart';
// import 'package:krs_app/navbar.dart';
// import 'package:krs_app/admin_navbar.dart';
// import 'package:krs_app/providers/attendance_view_provider.dart';
// import 'package:krs_app/providers/mom_provider.dart';
// import 'package:krs_app/screens/notice/notices.dart';
// import 'package:krs_app/screens/profile.dart';
// import 'package:krs_app/providers/attendance_provider.dart';
// import 'package:krs_app/providers/loader.dart';
// import 'package:krs_app/providers/navprovider.dart';
// import 'package:krs_app/providers/admin_nav_provider.dart';
// import 'package:krs_app/providers/textdecorator.dart';
// import 'package:krs_app/screens/attendance/attendance_home.dart';
// import 'package:krs_app/screens/attendance/attendance_marking.dart';
// import 'package:krs_app/screens/signup.dart';
// import 'package:krs_app/screens/splash.dart';
// import 'package:krs_app/screens/waiting.dart';
// import 'package:provider/provider.dart';
// import 'package:krs_app/screens/loginsc.dart';
// import 'package:krs_app/providers/attendance_gateway_provider.dart';
// import 'package:krs_app/providers/user_selection_provider.dart';
// import 'package:krs_app/providers/user_attendance_provider.dart';
// import 'package:krs_app/screens/attendance/attendance_gateway.dart';
// import 'package:krs_app/providers/member_management_provider.dart';
// import './firebase_options.dart';
// import 'package:flutter/services.dart';

// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
// }

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await dotenv.load();
//   await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
//   runApp(
//     MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => AttendanceProvider()),
//         ChangeNotifierProvider(create: (_) => OutlinedTextProvider()),
//         ChangeNotifierProvider(create: (_) => LoaderProvider()),
//         ChangeNotifierProvider(create: (_) => NavigationProvider()),
//         ChangeNotifierProvider(create: (_) => AdminNavigationProvider()),
//         ChangeNotifierProvider(create: (_) => AttendanceViewProvider()),
//         ChangeNotifierProvider(create: (_) => AttendanceGatewayProvider()),
//         ChangeNotifierProvider(create: (_) => UserSelectionProvider()),
//         ChangeNotifierProvider(create: (_) => UserAttendanceProvider()),
//         ChangeNotifierProvider(create: (_) => MoMProvider()),
//         ChangeNotifierProvider(create: (_) => MemberManagementProvider()),
//         ChangeNotifierProvider(create: (_) => NoticeProvider()),
//         ChangeNotifierProvider(create: (_) => NotificationProvider()),
//       ],
//       child: const MyApp(),
//     ),
//   );
// }

// class MyApp extends StatefulWidget {
//   const MyApp({super.key});

//   @override
//   State<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       theme: ThemeData(
//         fontFamily: 'Poppins',
//         textSelectionTheme: TextSelectionThemeData(cursorColor: Colors.black),
//         scaffoldBackgroundColor: const Color(0xff040E1E),
//         appBarTheme: AppBarTheme(
//           backgroundColor: Color(0xFFE5A122),
//           elevation: 0,
//         ),
//       ),
//       debugShowCheckedModeBanner: false,
//       initialRoute: '/',
//       routes: {
//         '/': (context) => const SplashScreen(),
//         '/main': (context) => Navbar(),
//         '/admin-main': (context) => AdminNavbar(),
//         '/signup': (context) => SignUp(),
//         '/wait': (context) => Waiting(),
//         '/login': (context) => LoginScreen(),
//         '/profile': (context) => const ProfileScreen(),
//         '/notices': (context) => NoticeBoardPage(),
//         '/attendance-home': (context) => AttendanceHomePage(),
//         '/attendance-marking': (context) => AttendanceMarkingPage(),
//         '/attendance-record': (context) => AttendanceRecordsPage(),
//         '/attendance-gateway': (context) => AttendanceGatewayPage(),
//         '/dashboard': (context) => const DashboardScreen(),
//       },
//     );
//   }
// }

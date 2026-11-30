import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../attendance/presentation/pages/user_attendance_detail_page.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../mom/presentation/pages/mom_view_page.dart';
import '../widgets/dashboard_shared_widgets.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  AuthUser? _user;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadUser());
  }

  Future<void> _loadUser() async {
    final authProvider = context.read<AuthProvider>();
    final user =
        authProvider.currentUser ?? await authProvider.loadCachedUser();
    if (mounted) {
      setState(() => _user = user);
    }
  }

  Future<void> _navigateToMyAttendance() async {
    final authProvider = context.read<AuthProvider>();
    final user =
        _user ??
        authProvider.currentUser ??
        await authProvider.loadCachedUser();
    if (!mounted) return;

    if (user != null && user.id.isNotEmpty) {
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder:
              (_) => UserAttendanceDetailPage(
                userId: user.id,
                userName: user.firstName,
                userDomain: user.domain,
                userImage: user.image,
                userRoll: user.roll,
              ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load user data. Please login again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    return Scaffold(
      appBar: DashboardAppBar(isTablet: isTablet),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            top: screenWidth * 0.10,
            left: screenWidth * 0.05,
            right: screenWidth * 0.05,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DashboardGreetingHeader(name: _user?.firstName ?? ''),
              SizedBox(height: screenHeight * 0.04),
              DashboardMenuCard(
                title: 'Minutes of Meeting',
                subtitle: 'View and edit MoM',
                icon: Icons.library_books_outlined,
                onTap:
                    () => Navigator.push<void>(
                      context,
                      MaterialPageRoute(builder: (_) => const MoMViewPage()),
                    ),
              ),
              SizedBox(height: screenHeight * 0.025),
              DashboardMenuCard(
                title: 'My Attendance',
                subtitle: 'Check your attendance records',
                icon: Icons.person_search,
                onTap: _navigateToMyAttendance,
              ),
              SizedBox(height: screenHeight * 0.025),
            ],
          ),
        ),
      ),
    );
  }
}

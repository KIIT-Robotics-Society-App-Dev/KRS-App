import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../attendance/presentation/pages/attendance_home_page.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../members/presentation/pages/member_management_hub_page.dart';
import '../../../mom/presentation/pages/mom_view_page.dart';
import '../../../notifications/presentation/pages/send_notification_page.dart';
import '../widgets/dashboard_shared_widgets.dart';
import '../widgets/upload_notice_dialog.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;
    final user = _user;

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
              DashboardGreetingHeader(name: user?.firstName ?? ''),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    (user?.designation.isNotEmpty ?? false)
                        ? user!.designation
                        : 'Loading...',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: isTablet ? 12 : 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              if (user?.isSuperUser ?? false) ...[
                DashboardMenuCard(
                  title: 'Member Management',
                  subtitle: 'Manage member approvals and roles',
                  icon: Icons.admin_panel_settings,
                  onTap:
                      () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MemberManagementHubPage(),
                        ),
                      ),
                ),
                SizedBox(height: screenHeight * 0.025),
              ],
              if (user?.isPrivilegedAdminOperationsUser ?? false) ...[
                DashboardMenuCard(
                  title: 'Attendance',
                  subtitle: 'Mark and manage student attendance',
                  icon: Icons.people_outline,
                  onTap:
                      () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AttendanceHomePage(),
                        ),
                      ),
                ),
                SizedBox(height: screenHeight * 0.025),
              ],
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
                title: 'Notice',
                subtitle: 'Upload Notices',
                icon: Icons.file_upload_outlined,
                onTap:
                    () => showDialog<void>(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => const UploadNoticeDialog(),
                    ),
              ),
              if (user?.isSuperUser ?? false) ...[
                SizedBox(height: screenHeight * 0.025),
                DashboardMenuCard(
                  title: 'Send Notification',
                  subtitle: 'Broadcast notification to all users',
                  icon: Icons.notifications_active_outlined,
                  onTap:
                      () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SendNotificationPage(),
                        ),
                      ),
                ),
              ],
              SizedBox(height: screenHeight * 0.025),
            ],
          ),
        ),
      ),
    );
  }
}

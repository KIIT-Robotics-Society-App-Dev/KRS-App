import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../notices/presentation/pages/notices_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../providers/navigation_provider.dart';
import '../widgets/dashboard_shared_widgets.dart';
import 'admin_dashboard_page.dart';

class AdminNavbarPage extends StatelessWidget {
  const AdminNavbarPage({super.key});

  static const List<Widget> _screens = [
    AdminDashboardPage(),
    NoticesPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final navProvider = context.watch<AdminNavigationProvider>();
    return AppBottomNavShell(
      screens: _screens,
      currentIndex: navProvider.currentIndex,
      onTabSelected: navProvider.setIndex,
    );
  }
}

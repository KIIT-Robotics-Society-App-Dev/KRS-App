import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../notices/presentation/pages/notices_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../providers/navigation_provider.dart';
import '../widgets/dashboard_shared_widgets.dart';
import 'dashboard_page.dart';

class MainNavbarPage extends StatelessWidget {
  const MainNavbarPage({super.key});

  static const List<Widget> _screens = [
    DashboardPage(),
    NoticesPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final navProvider = context.watch<NavigationProvider>();
    return AppBottomNavShell(
      screens: _screens,
      currentIndex: navProvider.currentIndex,
      onTabSelected: navProvider.setIndex,
    );
  }
}

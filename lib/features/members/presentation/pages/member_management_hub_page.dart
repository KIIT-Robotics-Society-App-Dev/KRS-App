import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/member_management_provider.dart';
import 'approve_pending_members_page.dart';
import 'change_member_role_page.dart';
import 'change_member_status_page.dart';

class MemberManagementHubPage extends StatelessWidget {
  const MemberManagementHubPage({super.key});

  void _navigateTo(BuildContext context, Widget destination) {
    context.read<MemberManagementProvider>().clearState();
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        toolbarHeight: isTablet ? 70 : 56,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
            size: isTablet ? 28 : 24,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Member Management',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 32 : 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: screenHeight * 0.012),
                Text(
                  'Choose an option to continue',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: isTablet ? 18 : 16,
                  ),
                ),
                SizedBox(height: screenHeight * 0.05),
                _buildMemberCard(
                  title: 'Approve Pending Users',
                  subtitle: 'Review and approve new member requests',
                  icon: Icons.person_add,
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                  isTablet: isTablet,
                  onTap:
                      () => _navigateTo(
                        context,
                        const ApprovePendingMembersPage(),
                      ),
                ),
                SizedBox(height: screenHeight * 0.025),
                _buildMemberCard(
                  title: 'Change Member Role',
                  subtitle: 'Update member roles',
                  icon: Icons.badge,
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                  isTablet: isTablet,
                  onTap:
                      () => _navigateTo(context, const ChangeMemberRolePage()),
                ),
                SizedBox(height: screenHeight * 0.025),
                _buildMemberCard(
                  title: 'Change Member Status',
                  subtitle: 'Activate or deactivate member accounts',
                  icon: Icons.toggle_on,
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                  isTablet: isTablet,
                  onTap:
                      () =>
                          _navigateTo(context, const ChangeMemberStatusPage()),
                ),
                SizedBox(height: screenHeight * 0.1),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMemberCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required double screenWidth,
    required double screenHeight,
    required bool isTablet,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(screenWidth * 0.05),
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
          border: Border.all(color: AppColors.gold.withAlpha(78), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(screenWidth * 0.03),
              decoration: BoxDecoration(
                color: AppColors.gold.withAlpha(51),
                borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
              ),
              child: Icon(
                icon,
                color: AppColors.gold,
                size: isTablet ? 30 : 24,
              ),
            ),
            SizedBox(width: screenWidth * 0.04),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize:
                          isTablet ? screenWidth * 0.06 : screenWidth * 0.045,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.005),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: isTablet ? 16 : screenWidth * 0.038,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: AppColors.gold,
              size: isTablet ? 20 : 16,
            ),
          ],
        ),
      ),
    );
  }
}

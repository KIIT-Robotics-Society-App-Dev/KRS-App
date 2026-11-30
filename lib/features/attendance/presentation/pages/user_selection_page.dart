import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/search_bar_field.dart';
import '../providers/user_selection_provider.dart';
import 'user_attendance_detail_page.dart';

class UserSelectionPage extends StatelessWidget {
  const UserSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<UserSelectionProvider>(
      create: (_) => sl<UserSelectionProvider>()..fetchMembers(),
      child: const _UserSelectionBody(),
    );
  }
}

class _UserSelectionBody extends StatefulWidget {
  const _UserSelectionBody();

  @override
  State<_UserSelectionBody> createState() => _UserSelectionBodyState();
}

class _UserSelectionBodyState extends State<_UserSelectionBody> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(
              'SELECT MEMBER',
              style: TextStyle(
                color: AppColors.gold,
                fontSize: isTablet ? 28 : 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Container(
              padding: EdgeInsets.all(isTablet ? 10 : 8),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(26),
                borderRadius: BorderRadius.circular(isTablet ? 10 : 8),
              ),
              child: Icon(
                Icons.person_search,
                color: Colors.white,
                size: isTablet ? 28 : 24,
              ),
            ),
          ],
        ),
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
      body: Consumer<UserSelectionProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  top: screenWidth * 0.01,
                  left: screenWidth * 0.04,
                  right: screenWidth * 0.04,
                  bottom: screenWidth * 0.02,
                ),
                child: SearchBarField(
                  controller: _searchController,
                  onChanged: provider.updateSearchQuery,
                  placeholder: 'Search by name or roll number',
                ),
              ),
              Expanded(
                child: Skeletonizer(
                  enabled: provider.isLoading,
                  child:
                      provider.isLoading
                          ? ListView.builder(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.04,
                            ),
                            itemCount: 6,
                            itemBuilder:
                                (_, __) => Container(
                                  margin: EdgeInsets.only(
                                    bottom: screenHeight * 0.02,
                                  ),
                                  padding: EdgeInsets.all(screenWidth * 0.04),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardDark,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 24,
                                        backgroundColor: Colors.grey[300],
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: 140,
                                              height: 16,
                                              color: Colors.grey[300],
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              width: 90,
                                              height: 12,
                                              color: Colors.grey[300],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                          )
                          : provider.error != null
                          ? Center(
                            child: Padding(
                              padding: EdgeInsets.all(screenWidth * 0.06),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: Colors.red,
                                    size: isTablet ? 80 : 60,
                                  ),
                                  SizedBox(height: screenHeight * 0.02),
                                  const Text(
                                    'Something went wrong',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: screenHeight * 0.01),
                                  Text(
                                    provider.error!,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.grey[400]),
                                  ),
                                  SizedBox(height: screenHeight * 0.03),
                                  ElevatedButton(
                                    onPressed: provider.fetchMembers,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.gold,
                                      foregroundColor: Colors.black,
                                    ),
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          )
                          : provider.filteredMembers.isEmpty
                          ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.person_off_outlined,
                                  size: isTablet ? 100 : 70,
                                  color: Colors.grey[400],
                                ),
                                SizedBox(height: screenHeight * 0.02),
                                Text(
                                  provider.allMembers.isEmpty
                                      ? 'No members found'
                                      : 'No members match your search',
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: isTablet ? 18 : 15,
                                  ),
                                ),
                                if (provider.allMembers.isEmpty) ...[
                                  SizedBox(height: screenHeight * 0.02),
                                  ElevatedButton(
                                    onPressed: provider.fetchMembers,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.gold,
                                      foregroundColor: Colors.black,
                                    ),
                                    child: const Text('Load Members'),
                                  ),
                                ],
                              ],
                            ),
                          )
                          : ListView.builder(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.04,
                            ),
                            itemCount: provider.filteredMembers.length,
                            itemBuilder: (context, index) {
                              final member = provider.filteredMembers[index];
                              return InkWell(
                                onTap:
                                    () => Navigator.push<void>(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) => UserAttendanceDetailPage(
                                              userId: member.id,
                                              userName: member.name,
                                              userDomain: member.domain,
                                              userImage: member.image,
                                              userRoll: member.roll,
                                            ),
                                      ),
                                    ),
                                child: Container(
                                  margin: EdgeInsets.only(
                                    bottom: screenHeight * 0.015,
                                  ),
                                  padding: EdgeInsets.all(screenWidth * 0.04),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardDark,
                                    borderRadius: BorderRadius.circular(
                                      isTablet ? 16 : 12,
                                    ),
                                    border: Border.all(
                                      color: AppColors.gold.withAlpha(78),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: isTablet ? 28 : 24,
                                        backgroundColor: AppColors.gold,
                                        backgroundImage:
                                            member.image.isNotEmpty
                                                ? NetworkImage(member.image)
                                                : null,
                                        child:
                                            member.image.isEmpty
                                                ? Text(
                                                  member.name.isNotEmpty
                                                      ? member.name[0]
                                                          .toUpperCase()
                                                      : 'U',
                                                  style: const TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                )
                                                : null,
                                      ),
                                      SizedBox(width: screenWidth * 0.03),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              member.name,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: isTablet ? 18 : 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              'Roll #${member.roll} • ${member.domain}',
                                              style: TextStyle(
                                                color: Colors.grey[400],
                                                fontSize: isTablet ? 14 : 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward_ios,
                                        color: AppColors.gold,
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/user_attendance_provider.dart';

class UserAttendanceDetailPage extends StatelessWidget {
  const UserAttendanceDetailPage({
    super.key,
    required this.userId,
    required this.userName,
    required this.userDomain,
    required this.userImage,
    required this.userRoll,
  });

  final String userId;
  final String userName;
  final String userDomain;
  final String userImage;
  final String userRoll;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    return ChangeNotifierProvider<UserAttendanceProvider>(
      create:
          (_) =>
              sl<UserAttendanceProvider>()..fetchUserAttendance(
                userId: userId,
                userName: userName,
                userDomain: userDomain,
              ),
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Text(
                'DETAILS',
                style: TextStyle(
                  color: AppColors.gold,
                  fontSize: isTablet ? 28 : screenWidth * 0.065,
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
                  Icons.person_pin,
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
        body: Consumer<UserAttendanceProvider>(
          builder: (context, provider, _) {
            return Column(
              children: [
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(
                    left: screenWidth * 0.04,
                    right: screenWidth * 0.04,
                    top: screenWidth * 0.02,
                    bottom: screenWidth * 0.04,
                  ),
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  decoration: BoxDecoration(
                    color: AppColors.cardDark,
                    borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
                    border: Border.all(
                      color: AppColors.gold.withAlpha(78),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: isTablet ? 40 : 35,
                        backgroundColor: AppColors.gold,
                        backgroundImage:
                            userImage.isNotEmpty
                                ? NetworkImage(userImage)
                                : null,
                        child:
                            userImage.isEmpty
                                ? Text(
                                  userName.isNotEmpty
                                      ? userName[0].toUpperCase()
                                      : 'U',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: isTablet ? 28 : 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                                : null,
                      ),
                      SizedBox(width: screenWidth * 0.04),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isTablet ? 24 : 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              userDomain,
                              style: TextStyle(
                                color: AppColors.gold.withAlpha(204),
                                fontSize: isTablet ? 18 : 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Roll No: $userRoll',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: isTablet ? 16 : 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
                              itemCount: 5,
                              itemBuilder:
                                  (_, __) => Container(
                                    margin: EdgeInsets.only(
                                      bottom: screenHeight * 0.015,
                                    ),
                                    padding: EdgeInsets.all(screenWidth * 0.04),
                                    decoration: BoxDecoration(
                                      color: AppColors.cardDark,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 160,
                                          height: 16,
                                          color: Colors.grey[300],
                                        ),
                                        const SizedBox(height: 8),
                                        Container(
                                          width: 100,
                                          height: 12,
                                          color: Colors.grey[300],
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
                                    Text(
                                      'Error: ${provider.error}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: Colors.red),
                                    ),
                                    SizedBox(height: screenHeight * 0.02),
                                    ElevatedButton(
                                      onPressed:
                                          () => provider.fetchUserAttendance(
                                            userId: userId,
                                            userName: userName,
                                            userDomain: userDomain,
                                          ),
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
                            : provider.attendanceRecords.isEmpty
                            ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.event_busy,
                                    size: isTablet ? 100 : 70,
                                    color: Colors.grey[400],
                                  ),
                                  SizedBox(height: screenHeight * 0.02),
                                  Text(
                                    'No attendance records found',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isTablet ? 20 : 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'This user has no attendance history',
                                    style: TextStyle(color: Colors.grey[400]),
                                  ),
                                  SizedBox(height: screenHeight * 0.02),
                                  ElevatedButton(
                                    onPressed:
                                        () => provider.fetchUserAttendance(
                                          userId: userId,
                                          userName: userName,
                                          userDomain: userDomain,
                                        ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.gold,
                                      foregroundColor: Colors.black,
                                    ),
                                    child: const Text('Load Attendance'),
                                  ),
                                ],
                              ),
                            )
                            : ListView.builder(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.04,
                              ),
                              itemCount: provider.attendanceRecords.length,
                              itemBuilder: (context, index) {
                                final item = provider.attendanceRecords[index];
                                final statusColor = provider.getStatusColor(
                                  item.status,
                                );
                                return Container(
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
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.topic,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: isTablet ? 18 : 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${item.date} • ${item.categoryType}',
                                              style: TextStyle(
                                                color: Colors.grey[400],
                                                fontSize: isTablet ? 14 : 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusColor.withAlpha(38),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: statusColor,
                                          ),
                                        ),
                                        child: Text(
                                          item.status,
                                          style: TextStyle(
                                            color: statusColor,
                                            fontSize: isTablet ? 13 : 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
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
      ),
    );
  }
}

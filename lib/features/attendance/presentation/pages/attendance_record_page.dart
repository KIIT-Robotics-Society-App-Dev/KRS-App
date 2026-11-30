import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/search_bar_field.dart';
import '../providers/attendance_records_provider.dart';
import 'attendance_view_page.dart';

class AttendanceRecordsPage extends StatefulWidget {
  const AttendanceRecordsPage({super.key});

  @override
  State<AttendanceRecordsPage> createState() => _AttendanceRecordsPageState();
}

class _AttendanceRecordsPageState extends State<AttendanceRecordsPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceRecordsProvider>().fetchRecords();
    });
  }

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
              'RECORDS',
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
                Icons.history,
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
      body: Consumer<AttendanceRecordsProvider>(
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
                  placeholder: 'Search by topic or date',
                ),
              ),
              Expanded(
                child: Skeletonizer(
                  enabled: provider.isLoading,
                  child:
                      provider.isLoading
                          ? _buildSkeletonList(
                            screenWidth,
                            screenHeight,
                            isTablet,
                          )
                          : provider.error != null
                          ? _buildErrorWidget(
                            provider,
                            screenWidth,
                            screenHeight,
                            isTablet,
                          )
                          : provider.filteredRecords.isEmpty
                          ? _buildEmptyWidget(
                            provider,
                            screenWidth,
                            screenHeight,
                            isTablet,
                          )
                          : _buildRecordsList(
                            provider,
                            screenWidth,
                            screenHeight,
                            isTablet,
                          ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSkeletonList(
    double screenWidth,
    double screenHeight,
    bool isTablet,
  ) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
      itemCount: 6,
      itemBuilder:
          (_, __) => Container(
            margin: EdgeInsets.only(bottom: screenHeight * 0.02),
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
              border: Border.all(color: Colors.grey.withAlpha(78)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 18,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 8),
                Container(
                  width: screenWidth * 0.4,
                  height: 14,
                  color: Colors.grey[300],
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildErrorWidget(
    AttendanceRecordsProvider provider,
    double screenWidth,
    double screenHeight,
    bool isTablet,
  ) {
    return Center(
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
            Text(
              'Something went wrong',
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 24 : 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            Text(
              provider.error!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: isTablet ? 16 : 14,
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            ElevatedButton(
              onPressed: provider.fetchRecords,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.black,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget(
    AttendanceRecordsProvider provider,
    double screenWidth,
    double screenHeight,
    bool isTablet,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: isTablet ? 100 : 70,
            color: Colors.grey[400],
          ),
          SizedBox(height: screenHeight * 0.02),
          Text(
            provider.allRecords.isEmpty
                ? 'No attendance records found'
                : 'No records match your search',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: isTablet ? 18 : 15,
            ),
          ),
          if (provider.allRecords.isEmpty) ...[
            SizedBox(height: screenHeight * 0.02),
            ElevatedButton(
              onPressed: provider.fetchRecords,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.black,
              ),
              child: const Text('Load Records'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecordsList(
    AttendanceRecordsProvider provider,
    double screenWidth,
    double screenHeight,
    bool isTablet,
  ) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
      itemCount: provider.filteredRecords.length,
      itemBuilder: (context, index) {
        final attendance = provider.filteredRecords[index];
        return InkWell(
          onTap:
              () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => AttendanceViewPage(
                        title: attendance.topic,
                        date: attendance.date,
                      ),
                ),
              ),
          child: Container(
            margin: EdgeInsets.only(bottom: screenHeight * 0.02),
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
              border: Border.all(color: AppColors.gold.withAlpha(78)),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(isTablet ? 12 : 10),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withAlpha(51),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.event_note,
                    color: AppColors.gold,
                    size: isTablet ? 28 : 22,
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        attendance.topic,
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: isTablet ? 18 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        attendance.date,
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
    );
  }
}

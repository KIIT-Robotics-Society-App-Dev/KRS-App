import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/search_bar_field.dart';
import '../../domain/entities/attendance_entities.dart';
import 'attendance_view_page.dart';

class FilteredAttendanceRecordsPage extends StatefulWidget {
  const FilteredAttendanceRecordsPage({
    super.key,
    required this.attendanceRecords,
    required this.fromDate,
    required this.toDate,
  });

  final List<Attendance> attendanceRecords;
  final DateTime fromDate;
  final DateTime toDate;

  @override
  State<FilteredAttendanceRecordsPage> createState() =>
      _FilteredAttendanceRecordsPageState();
}

class _FilteredAttendanceRecordsPageState
    extends State<FilteredAttendanceRecordsPage> {
  final TextEditingController _searchController = TextEditingController();
  late List<Attendance> _filteredRecords;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _filteredRecords = widget.attendanceRecords;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterRecords(String query) {
    final q = query.toLowerCase();
    setState(() {
      _searchQuery = query;
      _filteredRecords =
          widget.attendanceRecords
              .where(
                (record) =>
                    record.topic.toLowerCase().contains(q) ||
                    record.date.toLowerCase().contains(q),
              )
              .toList();
    });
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
              'FILTERED RECORDS',
              style: TextStyle(
                color: AppColors.gold,
                fontSize: isTablet ? 24 : 20,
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
                Icons.filter_list,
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
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.04,
              vertical: screenWidth * 0.02,
            ),
            padding: EdgeInsets.all(screenWidth * 0.03),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
              border: Border.all(color: AppColors.gold.withAlpha(78), width: 1),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.date_range,
                  color: AppColors.gold,
                  size: isTablet ? 24 : 20,
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: Text(
                    '${DateFormatter.toApiRangeDate(widget.fromDate)} - '
                    '${DateFormatter.toApiRangeDate(widget.toDate)}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isTablet ? 16 : 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withAlpha(51),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_filteredRecords.length} records',
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: isTablet ? 14 : 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              left: screenWidth * 0.04,
              right: screenWidth * 0.04,
              bottom: screenWidth * 0.02,
            ),
            child: SearchBarField(
              controller: _searchController,
              onChanged: _filterRecords,
              placeholder: 'Search by topic',
            ),
          ),
          Expanded(
            child:
                _filteredRecords.isEmpty
                    ? Center(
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
                            _searchQuery.isEmpty
                                ? 'No records found for this date range'
                                : 'No records match your search',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: isTablet ? 18 : 15,
                            ),
                          ),
                        ],
                      ),
                    )
                    : ListView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.04,
                      ),
                      itemCount: _filteredRecords.length,
                      itemBuilder: (context, index) {
                        final attendance = _filteredRecords[index];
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
                            margin: EdgeInsets.only(
                              bottom: screenHeight * 0.02,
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                    ),
          ),
        ],
      ),
    );
  }
}

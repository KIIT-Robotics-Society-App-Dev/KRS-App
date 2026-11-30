import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/toast_helper.dart';
import '../providers/attendance_gateway_provider.dart';
import 'attendance_record_page.dart';
import 'filtered_attendance_record_page.dart';
import 'user_selection_page.dart';

class AttendanceGatewayPage extends StatelessWidget {
  const AttendanceGatewayPage({super.key});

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
                  'View Attendance',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 32 : 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: screenHeight * 0.012),
                Text(
                  'Select how you want to view attendance records',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: isTablet ? 18 : 16,
                  ),
                ),
                SizedBox(height: screenHeight * 0.05),
                _buildOptionCard(
                  title: 'View & Edit Attendance Between',
                  subtitle: 'Filter records by specific date range',
                  icon: Icons.date_range,
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                  isTablet: isTablet,
                  onTap: () => _showDateRangeDialog(context),
                ),
                SizedBox(height: screenHeight * 0.025),
                _buildOptionCard(
                  title: 'Individual Attendance',
                  subtitle: 'Check attendance history of a specific member',
                  icon: Icons.person_search,
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                  isTablet: isTablet,
                  onTap:
                      () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const UserSelectionPage(),
                        ),
                      ),
                ),
                SizedBox(height: screenHeight * 0.025),
                _buildOptionCard(
                  title: 'Show All Attendance',
                  subtitle: 'Browse complete attendance history',
                  icon: Icons.view_list,
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                  isTablet: isTablet,
                  onTap:
                      () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AttendanceRecordsPage(),
                        ),
                      ),
                ),
                SizedBox(height: screenHeight * 0.1),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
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
                          isTablet ? screenWidth * 0.055 : screenWidth * 0.045,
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

  void _showDateRangeDialog(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => ChangeNotifierProvider<AttendanceGatewayProvider>(
            create: (_) => sl<AttendanceGatewayProvider>(),
            child: Consumer<AttendanceGatewayProvider>(
              builder: (dialogContext, provider, _) {
                return Dialog(
                  backgroundColor: AppColors.cardDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(isTablet ? 20 : 16),
                  ),
                  child: Container(
                    width: isTablet ? screenWidth * 0.6 : screenWidth * 0.9,
                    padding: EdgeInsets.all(screenWidth * 0.06),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select Date Range',
                          style: TextStyle(
                            color: AppColors.gold,
                            fontSize: isTablet ? 24 : 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.025),
                        _DatePickerField(
                          label: 'From Date',
                          selectedDate: provider.fromDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                          onPicked: provider.setFromDate,
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        _DatePickerField(
                          label: 'To Date',
                          selectedDate: provider.toDate,
                          firstDate: provider.fromDate ?? DateTime(2020),
                          lastDate: DateTime.now(),
                          onPicked: provider.setToDate,
                        ),
                        SizedBox(height: screenHeight * 0.03),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed:
                                    provider.isLoading
                                        ? null
                                        : () {
                                          provider.clearDates();
                                          Navigator.pop(dialogContext);
                                        },
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.grey),
                                  padding: EdgeInsets.symmetric(
                                    vertical: isTablet ? 16 : 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      isTablet ? 12 : 8,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: isTablet ? 16 : 14,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.04),
                            Expanded(
                              child: ElevatedButton(
                                onPressed:
                                    (!provider.canProceed || provider.isLoading)
                                        ? null
                                        : () async {
                                          final result =
                                              await provider
                                                  .fetchAttendanceByRange();
                                          if (!dialogContext.mounted) return;
                                          await result.fold(
                                            onFailure:
                                                (failure) => ToastHelper.error(
                                                  failure.message,
                                                ),
                                            onSuccess: (records) async {
                                              final from = provider.fromDate!;
                                              final to = provider.toDate!;
                                              Navigator.pop(dialogContext);
                                              if (!context.mounted) return;
                                              await Navigator.push<void>(
                                                context,
                                                MaterialPageRoute(
                                                  builder:
                                                      (_) =>
                                                          FilteredAttendanceRecordsPage(
                                                            attendanceRecords:
                                                                records,
                                                            fromDate: from,
                                                            toDate: to,
                                                          ),
                                                ),
                                              );
                                            },
                                          );
                                        },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.gold,
                                  padding: EdgeInsets.symmetric(
                                    vertical: isTablet ? 16 : 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      isTablet ? 12 : 8,
                                    ),
                                  ),
                                ),
                                child:
                                    provider.isLoading
                                        ? SizedBox(
                                          height: isTablet ? 20 : 16,
                                          width: isTablet ? 20 : 16,
                                          child:
                                              const CircularProgressIndicator(
                                                color: Colors.black,
                                                strokeWidth: 2,
                                              ),
                                        )
                                        : Text(
                                          'View Records',
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: isTablet ? 16 : 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.label,
    required this.selectedDate,
    required this.firstDate,
    required this.lastDate,
    required this.onPicked,
  });

  final String label;
  final DateTime? selectedDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime?> onPicked;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: isTablet ? 16 : 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? lastDate,
              firstDate: firstDate,
              lastDate: lastDate,
              builder: (context, child) {
                return Theme(
                  data: ThemeData.dark().copyWith(
                    colorScheme: const ColorScheme.dark(
                      primary: AppColors.gold,
                      onPrimary: Colors.black,
                      surface: AppColors.cardDark,
                      onSurface: Colors.white,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              onPicked(picked);
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.gold.withAlpha(78)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedDate != null
                      ? DateFormatter.toApiRangeDate(selectedDate!)
                      : 'Select $label',
                  style: TextStyle(
                    color:
                        selectedDate != null ? Colors.white : Colors.grey[500],
                    fontSize: isTablet ? 16 : 14,
                  ),
                ),
                const Icon(
                  Icons.calendar_today,
                  color: AppColors.gold,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

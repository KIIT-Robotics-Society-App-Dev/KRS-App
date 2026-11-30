import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../domain/entities/attendance_entities.dart';
import '../providers/attendance_view_provider.dart';

class AttendanceViewPage extends StatelessWidget {
  const AttendanceViewPage({
    super.key,
    required this.title,
    required this.date,
  });

  final String title;
  final String date;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AttendanceViewProvider>(
      create: (_) => sl<AttendanceViewProvider>()..fetchAttendance(date, title),
      child: _AttendanceViewBody(title: title, date: date),
    );
  }
}

class _AttendanceViewBody extends StatelessWidget {
  const _AttendanceViewBody({required this.title, required this.date});

  final String title;
  final String date;

  Color _statusColor(String status) {
    switch (status) {
      case 'Present':
        return Colors.green;
      case 'Present Online':
        return AppColors.gold;
      case 'Absent':
      case 'Absent with reason':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _showDeleteDialog(
    BuildContext context,
    AttendanceViewProvider provider,
  ) async {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder:
          (dialogContext) => Dialog(
            backgroundColor: AppColors.cardDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(isTablet ? 20 : 16),
            ),
            child: Padding(
              padding: EdgeInsets.all(screenWidth * 0.06),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.delete_forever, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    'Delete Attendance Record?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isTablet ? 22 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Are you sure you want to delete this entire attendance record? This action cannot be undone.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.grey),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          onPressed: () async {
                            Navigator.pop(dialogContext);
                            showDialog<void>(
                              context: context,
                              barrierDismissible: false,
                              builder:
                                  (_) => const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.gold,
                                    ),
                                  ),
                            );

                            final result =
                                await provider.deleteCurrentAttendance();
                            if (!context.mounted) return;
                            Navigator.pop(context); // loading dialog

                            await result.fold(
                              onFailure:
                                  (failure) => ToastHelper.error(
                                    'Error deleting record: ${failure.message}',
                                  ),
                              onSuccess: (_) async {
                                await ToastHelper.success(
                                  'Attendance record deleted successfully',
                                  long: true,
                                );
                                if (context.mounted) {
                                  Navigator.pop(context);
                                  if (Navigator.canPop(context)) {
                                    Navigator.pop(context);
                                  }
                                }
                              },
                            );
                          },
                          child: const Text(
                            'Delete',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }

  void _showRemarksDialog(BuildContext context, String remarks) {
    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            backgroundColor: AppColors.cardDark,
            title: const Text(
              'Absence Reason',
              style: TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(remarks, style: const TextStyle(color: Colors.white)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(
                  'Close',
                  style: TextStyle(color: AppColors.gold),
                ),
              ),
            ],
          ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    AttendanceViewProvider provider,
    AttendanceRecord record,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    var status =
        AppConstants.attendanceStatuses.contains(record.status)
            ? record.status
            : AppConstants.attendanceStatuses.first;
    var remarks = record.remarks ?? '';
    final remarksController = TextEditingController(text: remarks);
    var showRemarksField = status == AttendanceStatus.absentWithReason.value;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder:
              (context, setDialogState) => Dialog(
                backgroundColor: AppColors.cardDark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(isTablet ? 20 : 16),
                ),
                child: Container(
                  width: isTablet ? screenWidth * 0.6 : screenWidth * 0.9,
                  padding: EdgeInsets.all(screenWidth * 0.06),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.all(isTablet ? 16 : 12),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withAlpha(51),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.edit,
                            color: AppColors.gold,
                            size: isTablet ? 48 : 36,
                          ),
                        ),
                        SizedBox(height: screenWidth * 0.02),
                        Text(
                          'Edit Attendance',
                          style: TextStyle(
                            color: AppColors.gold,
                            fontSize: isTablet ? 24 : 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: screenWidth * 0.02),
                        Text(
                          record.name,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 18 : 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: screenWidth * 0.04),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(
                              isTablet ? 16 : 12,
                            ),
                            border: Border.all(
                              color: AppColors.gold,
                              width: 1.5,
                            ),
                          ),
                          child: DropdownButtonFormField<String>(
                            initialValue: status,
                            decoration: InputDecoration(
                              labelText: 'Status',
                              labelStyle: TextStyle(
                                color: Colors.white70,
                                fontSize: isTablet ? 16 : 14,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.04,
                                vertical: isTablet ? 16 : 12,
                              ),
                            ),
                            items:
                                AppConstants.attendanceStatuses
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(
                                          s,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: isTablet ? 16 : 14,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (val) {
                              if (val == null) return;
                              setDialogState(() {
                                status = val;
                                showRemarksField =
                                    status ==
                                    AttendanceStatus.absentWithReason.value;
                                if (!showRemarksField) {
                                  remarks = '';
                                  remarksController.clear();
                                }
                              });
                            },
                            dropdownColor: AppColors.background,
                            iconEnabledColor: AppColors.gold,
                          ),
                        ),
                        if (showRemarksField) ...[
                          SizedBox(height: screenWidth * 0.04),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(
                                isTablet ? 16 : 12,
                              ),
                              border: Border.all(
                                color: AppColors.gold,
                                width: 1.5,
                              ),
                            ),
                            child: TextField(
                              controller: remarksController,
                              onChanged: (val) => remarks = val,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isTablet ? 16 : 14,
                              ),
                              maxLines: 3,
                              decoration: InputDecoration(
                                labelText: 'Absence Reason *',
                                labelStyle: TextStyle(
                                  color: Colors.white70,
                                  fontSize: isTablet ? 16 : 14,
                                ),
                                hintText:
                                    'Please provide reason for absence...',
                                hintStyle: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: isTablet ? 14 : 12,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.all(
                                  screenWidth * 0.04,
                                ),
                              ),
                            ),
                          ),
                        ],
                        SizedBox(height: screenWidth * 0.06),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.of(dialogContext).pop();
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
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.04),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  if (status ==
                                          AttendanceStatus
                                              .absentWithReason
                                              .value &&
                                      remarks.trim().isEmpty) {
                                    ToastHelper.error(
                                      'Please provide a reason for absence',
                                    );
                                    return;
                                  }
                                  provider.updateRecordStatusAndReason(
                                    record.userId,
                                    status,
                                    status ==
                                            AttendanceStatus
                                                .absentWithReason
                                                .value
                                        ? remarks
                                        : null,
                                  );
                                  Navigator.of(dialogContext).pop();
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
                                child: Text(
                                  'Save',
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
                ),
              ),
        );
      },
    ).whenComplete(remarksController.dispose);
  }

  Future<void> _handleSaveAttendance(
    BuildContext context,
    AttendanceViewProvider provider,
  ) async {
    final result = await provider.saveAllChanges();
    if (!context.mounted) return;
    await result.fold(
      onFailure:
          (failure) => _showSaveResultDialog(
            context,
            success: false,
            error: failure.message,
          ),
      onSuccess: (_) => _showSaveResultDialog(context, success: true),
    );
  }

  Future<void> _showSaveResultDialog(
    BuildContext context, {
    required bool success,
    String? error,
  }) async {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder:
          (dialogContext) => Dialog(
            backgroundColor: AppColors.cardDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(isTablet ? 20 : 16),
            ),
            child: Container(
              width: isTablet ? screenWidth * 0.5 : screenWidth * 0.85,
              padding: EdgeInsets.all(screenWidth * 0.06),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(isTablet ? 20 : 16),
                    decoration: BoxDecoration(
                      color: (success ? Colors.green : Colors.red).withAlpha(
                        51,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      success ? Icons.check_circle : Icons.error,
                      color: success ? Colors.green : Colors.red,
                      size: isTablet ? 60 : 48,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    success ? 'Attendance Updated!' : 'Update Failed',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isTablet ? 24 : 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    success
                        ? 'Attendance has been successfully updated'
                        : (error ?? 'Failed to update attendance'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: isTablet ? 16 : 14,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.03),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: success ? Colors.green : Colors.red,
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
                        'OK',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 18 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;
    final provider = context.watch<AttendanceViewProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(
              'DETAILS',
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
              child: GestureDetector(
                onTap: () => _showDeleteDialog(context, provider),
                child: Icon(
                  Icons.delete_forever,
                  color: Colors.red,
                  size: isTablet ? 28 : 24,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        toolbarHeight: isTablet ? 70 : 50,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
            size: isTablet ? 28 : 24,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _buildBody(context, provider, screenWidth, screenHeight, isTablet),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AttendanceViewProvider provider,
    double screenWidth,
    double screenHeight,
    bool isTablet,
  ) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.gold, strokeWidth: 3),
      );
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: isTablet ? 120 : 80,
              color: Colors.red,
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              'Error: ${provider.error}',
              style: TextStyle(color: Colors.red, fontSize: isTablet ? 20 : 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final attendance = provider.attendance;
    return Column(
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
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: screenWidth * 0.02),
                  child: Text(
                    title,
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: isTablet ? 24 : 20,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(right: screenWidth * 0.02),
                child: Text(
                  date,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 18 : 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
          child: Row(
            children: [
              Expanded(
                child: _buildDropdownFilter(
                  hint: 'All Domains',
                  value: provider.selectedDomain,
                  items: AppConstants.domains,
                  onChanged: (val) => provider.selectedDomain = val,
                  screenWidth: screenWidth,
                  isTablet: isTablet,
                ),
              ),
              SizedBox(width: screenWidth * 0.02),
              Expanded(
                child: _buildDropdownFilter(
                  hint: 'All Status',
                  value: provider.selectedStatus,
                  items: AppConstants.attendanceStatuses,
                  onChanged: (val) => provider.selectedStatus = val,
                  screenWidth: screenWidth,
                  isTablet: isTablet,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: screenHeight * 0.02),
        Expanded(
          child:
              attendance == null
                  ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: isTablet ? 120 : 80,
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Text(
                          'Attendance record not found',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: isTablet ? 20 : 16,
                          ),
                        ),
                      ],
                    ),
                  )
                  : ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.04,
                    ),
                    itemCount: provider.filteredRecords.length,
                    itemBuilder: (context, index) {
                      final record = provider.filteredRecords[index];
                      final statusColor = _statusColor(record.status);
                      final hasRemarks =
                          record.status ==
                              AttendanceStatus.absentWithReason.value &&
                          record.remarks != null &&
                          record.remarks!.trim().isNotEmpty;

                      return Container(
                        margin: EdgeInsets.only(bottom: screenHeight * 0.015),
                        padding: EdgeInsets.all(screenWidth * 0.04),
                        decoration: BoxDecoration(
                          color: AppColors.cardDark,
                          borderRadius: BorderRadius.circular(
                            isTablet ? 16 : 12,
                          ),
                          border: Border.all(
                            color:
                                provider.isRecordChanged(record.userId)
                                    ? AppColors.gold
                                    : AppColors.gold.withAlpha(78),
                            width:
                                provider.isRecordChanged(record.userId) ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: isTablet ? 26 : 22,
                              backgroundColor: AppColors.gold,
                              backgroundImage:
                                  (record.image?.isNotEmpty ?? false)
                                      ? NetworkImage(record.image!)
                                      : null,
                              child:
                                  (record.image?.isEmpty ?? true)
                                      ? Text(
                                        record.name.isNotEmpty
                                            ? record.name[0].toUpperCase()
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    record.name,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isTablet ? 18 : 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Roll #${record.rollNo} • ${record.domain}',
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: isTablet ? 14 : 12,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  GestureDetector(
                                    onTap:
                                        hasRemarks
                                            ? () => _showRemarksDialog(
                                              context,
                                              record.remarks!,
                                            )
                                            : null,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor.withAlpha(38),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: statusColor),
                                      ),
                                      child: Text(
                                        record.status,
                                        style: TextStyle(
                                          color: statusColor,
                                          fontSize: isTablet ? 13 : 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: AppColors.gold,
                              ),
                              onPressed:
                                  () => _showEditDialog(
                                    context,
                                    provider,
                                    record,
                                  ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
        ),
        if (provider.hasUnsavedChanges)
          Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    provider.isSaving
                        ? null
                        : () => _handleSaveAttendance(context, provider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  padding: EdgeInsets.symmetric(vertical: isTablet ? 18 : 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
                  ),
                ),
                child:
                    provider.isSaving
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.black,
                            strokeWidth: 2,
                          ),
                        )
                        : Text(
                          'Save Attendance',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: isTablet ? 20 : 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDropdownFilter({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required double screenWidth,
    required bool isTablet,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
        border: Border.all(color: AppColors.gold, width: 1.5),
      ),
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: value,
        hint: Text(
          hint,
          style: TextStyle(color: Colors.white70, fontSize: isTablet ? 18 : 16),
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: isTablet ? 16 : 12,
          ),
        ),
        items:
            items
                .map(
                  (d) => DropdownMenuItem(
                    value: d,
                    child: Text(
                      d,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 18 : 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
        onChanged: onChanged,
        dropdownColor: AppColors.cardDark,
        iconEnabledColor: AppColors.gold,
      ),
    );
  }
}

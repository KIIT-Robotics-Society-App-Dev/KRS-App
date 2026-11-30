import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../../core/widgets/search_bar_field.dart';
import '../../domain/entities/attendance_entities.dart';
import '../providers/attendance_marking_provider.dart';
import '../widgets/absence_reason_dialog.dart';
import '../widgets/domain_filter_chips.dart';
import '../widgets/member_attendance_card.dart';

class AttendanceMarkingPage extends StatefulWidget {
  const AttendanceMarkingPage({super.key});

  @override
  State<AttendanceMarkingPage> createState() => _AttendanceMarkingPageState();
}

class _AttendanceMarkingPageState extends State<AttendanceMarkingPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMembers());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMembers() async {
    final provider = context.read<AttendanceMarkingProvider>();
    final result = await provider.fetchMembersForAttendance();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _isLoading = false);

    result.fold(
      onFailure:
          (failure) => ToastHelper.error(
            failure.message.isNotEmpty
                ? failure.message
                : 'Something went wrong while loading members',
          ),
      onSuccess: (_) {},
    );
  }

  Future<void> _handleSaveAttendance(
    BuildContext context,
    AttendanceMarkingProvider provider,
  ) async {
    final unmarked = provider.getUnmarkedMembers();
    if (unmarked.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please mark attendance for all members'),
          backgroundColor: Colors.red,
          action: SnackBarAction(
            label: 'Show',
            textColor: Colors.white,
            onPressed: provider.highlightUnmarkedMembers,
          ),
        ),
      );
      return;
    }

    final result = await provider.saveAttendance();
    if (!context.mounted) return;

    await result.fold(
      onFailure:
          (failure) => _showResultDialog(
            context,
            success: false,
            message: failure.message,
          ),
      onSuccess:
          (_) => _showResultDialog(
            context,
            success: true,
            message: 'Attendance has been successfully saved',
          ),
    );
  }

  Future<void> _showResultDialog(
    BuildContext context, {
    required bool success,
    required String message,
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
                    success ? 'Attendance Saved!' : 'Save Failed',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isTablet ? 24 : 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    message,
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
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        if (success && context.mounted) {
                          Navigator.pop(context);
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        }
                      },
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

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(
              'ATTENDANCE',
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
                Icons.list_alt,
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
      body: Consumer<AttendanceMarkingProvider>(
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
                  placeholder: 'Search members by name or roll',
                  onChanged: provider.updateSearchQuery,
                ),
              ),
              SizedBox(
                height: isTablet ? 80 : 60,
                child: Skeletonizer(
                  enabled: _isLoading,
                  child: const DomainFilterChips(),
                ),
              ),
              Expanded(
                child: Skeletonizer(
                  enabled: _isLoading,
                  child:
                      _isLoading
                          ? ListView.builder(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.04,
                            ),
                            itemCount: 5,
                            itemBuilder:
                                (_, __) => MemberAttendanceCard(
                                  member: const Member(
                                    id: 'skeleton',
                                    name: 'Loading Member',
                                    domain: 'Domain',
                                    roll: '000000',
                                    image: '',
                                  ),
                                  onStatusChanged: (_) {},
                                ),
                          )
                          : provider.filteredMembers.isEmpty
                          ? Center(
                            child: Text(
                              'No members found',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: isTablet ? 20 : 16,
                              ),
                            ),
                          )
                          : ListView.builder(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.04,
                            ),
                            itemCount: provider.filteredMembers.length,
                            itemBuilder: (context, index) {
                              final member = provider.filteredMembers[index];
                              return MemberAttendanceCard(
                                member: member,
                                onStatusChanged: (status) {
                                  if (status ==
                                      AttendanceStatus.absentWithReason.value) {
                                    showDialog<void>(
                                      context: context,
                                      barrierDismissible: false,
                                      builder:
                                          (_) => AbsenceReasonDialog(
                                            onCancel:
                                                () =>
                                                    provider.resetMemberStatus(
                                                      member.id,
                                                    ),
                                            onSave:
                                                (reason) => provider
                                                    .updateMemberStatusWithReason(
                                                      member.id,
                                                      status,
                                                      reason,
                                                    ),
                                          ),
                                    );
                                  } else {
                                    provider.updateMemberStatus(
                                      member.id,
                                      status,
                                    );
                                  }
                                },
                              );
                            },
                          ),
                ),
              ),
              if (!_isLoading && provider.members.isNotEmpty)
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
                        padding: EdgeInsets.symmetric(
                          vertical: isTablet ? 18 : 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            isTablet ? 16 : 12,
                          ),
                        ),
                      ),
                      child:
                          provider.isSaving
                              ? SizedBox(
                                height: isTablet ? 24 : 20,
                                width: isTablet ? 24 : 20,
                                child: const CircularProgressIndicator(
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
              if (screenHeight < 0) const SizedBox.shrink(),
            ],
          );
        },
      ),
    );
  }
}

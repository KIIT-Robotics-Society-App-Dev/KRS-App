import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/search_bar_field.dart';
import '../providers/member_management_provider.dart';
import '../widgets/member_page_widgets.dart';

class ChangeMemberStatusPage extends StatefulWidget {
  const ChangeMemberStatusPage({super.key});

  @override
  State<ChangeMemberStatusPage> createState() => _ChangeMemberStatusPageState();
}

class _ChangeMemberStatusPageState extends State<ChangeMemberStatusPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MemberManagementProvider>().loadAllMembers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _handleSubmit(
    BuildContext context,
    MemberManagementProvider provider,
  ) async {
    final success = await provider.submitStatusUpdates();
    if (!context.mounted) return;
    await showMemberResultDialog(
      context: context,
      success: success,
      successTitle: 'Success!',
      successMessage: 'Member status updated successfully!',
      failureTitle: 'Failed',
      failureMessage: provider.error ?? 'Failed to update member status',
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
              'CHANGE STATUS',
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
                Icons.toggle_on,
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
      body: Consumer<MemberManagementProvider>(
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
                  placeholder: 'Search members by name or email',
                ),
              ),
              MemberFilterChips(
                options: provider.availableStatuses,
                selectedFilter: provider.selectedFilter,
                onSelected: provider.updateFilter,
                uppercaseLabels: true,
              ),
              SizedBox(height: screenHeight * 0.01),
              Expanded(
                child: Skeletonizer(
                  enabled: provider.isLoading,
                  child:
                      provider.isLoading
                          ? const MemberSkeletonList()
                          : _buildBody(
                            context,
                            provider,
                            screenWidth,
                            screenHeight,
                            isTablet,
                          ),
                ),
              ),
              if (provider.hasChanges)
                Padding(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed:
                          provider.isSaving
                              ? null
                              : () => _handleSubmit(context, provider),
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
                              ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    height: isTablet ? 24 : 20,
                                    width: isTablet ? 24 : 20,
                                    child: const CircularProgressIndicator(
                                      color: Colors.black,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Updating...',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: isTablet ? 20 : 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              )
                              : Text(
                                'Update Status',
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
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MemberManagementProvider provider,
    double screenWidth,
    double screenHeight,
    bool isTablet,
  ) {
    if (provider.error != null) {
      return MemberErrorView(
        error: provider.error!,
        onRetry: provider.loadAllMembers,
      );
    }

    if (provider.filteredMembers.isEmpty) {
      return Center(
        child: Text(
          'No members found',
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: isTablet ? 20 : 16,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
      itemCount: provider.filteredMembers.length,
      itemBuilder: (context, index) {
        final member = provider.filteredMembers[index];
        final currentStatus =
            AppConstants.memberStatuses.contains(member.status)
                ? member.status
                : 'active';
        final selectedStatus =
            provider.memberUpdates[member.id] ?? currentStatus;
        final isModified = provider.memberUpdates.containsKey(member.id);

        return Container(
          margin: EdgeInsets.only(bottom: screenHeight * 0.02),
          padding: EdgeInsets.all(screenWidth * 0.04),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
            border: Border.all(
              color: isModified ? AppColors.gold : Colors.grey.withAlpha(78),
              width: isModified ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              MemberAvatar(member: member, isTablet: isTablet),
              SizedBox(width: screenWidth * 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 18 : 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      member.email,
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: isTablet ? 14 : 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      member.domain,
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: isTablet ? 13 : 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              DropdownButton<String>(
                value: selectedStatus,
                dropdownColor: AppColors.cardDark,
                iconEnabledColor: AppColors.gold,
                items:
                    AppConstants.memberStatuses.map((status) {
                      final color = _statusColor(status);
                      return DropdownMenuItem<String>(
                        value: status,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              status.toUpperCase(),
                              style: TextStyle(
                                color: color,
                                fontSize: isTablet ? 14 : 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                onChanged: (newStatus) {
                  if (newStatus == null) return;
                  if (newStatus == currentStatus) {
                    provider.clearMemberUpdate(member.id);
                  } else {
                    provider.updateMemberField(member.id, newStatus);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

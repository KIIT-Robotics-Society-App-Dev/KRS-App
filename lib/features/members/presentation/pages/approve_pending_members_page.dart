import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../../core/widgets/search_bar_field.dart';
import '../../domain/entities/managed_member.dart';
import '../providers/member_management_provider.dart';
import '../widgets/member_page_widgets.dart';

class ApprovePendingMembersPage extends StatefulWidget {
  const ApprovePendingMembersPage({super.key});

  @override
  State<ApprovePendingMembersPage> createState() =>
      _ApprovePendingMembersPageState();
}

class _ApprovePendingMembersPageState extends State<ApprovePendingMembersPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MemberManagementProvider>().loadPendingMembers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit(
    BuildContext context,
    MemberManagementProvider provider,
  ) async {
    final success = await provider.submitApprovals();
    if (!context.mounted) return;
    await showMemberResultDialog(
      context: context,
      success: success,
      successTitle: 'Success!',
      successMessage: 'Member approvals submitted successfully!',
      failureTitle: 'Failed',
      failureMessage: provider.error ?? 'Failed to submit approvals',
    );
  }

  Future<void> _showDeleteDialog(
    BuildContext context,
    MemberManagementProvider provider,
    ManagedMember member,
  ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder:
          (dialogContext) => AlertDialog(
            backgroundColor: AppColors.cardDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              'Delete Member Request?',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              "Are you sure you want to delete ${member.name}'s membership request? This action cannot be undone.",
              style: TextStyle(color: Colors.grey[300]),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () async {
                  Navigator.pop(dialogContext);
                  final success = await provider.deletePendingMember(member.id);
                  if (success) {
                    await ToastHelper.success(
                      'Member request deleted successfully',
                      long: true,
                    );
                  } else {
                    await ToastHelper.error(
                      provider.error ?? 'Failed to delete member request',
                      long: true,
                    );
                  }
                },
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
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
              'APPROVALS',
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
                Icons.pending_actions,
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
                  placeholder: 'Search pending members',
                ),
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
                                    'Submitting...',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: isTablet ? 20 : 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              )
                              : Text(
                                'Submit Approvals',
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
        onRetry: provider.loadPendingMembers,
      );
    }

    if (provider.filteredMembers.isEmpty) {
      return Center(
        child: Text(
          'No pending members found',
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
        final isSelected = provider.selectedMembers.contains(member.id);

        return Container(
          margin: EdgeInsets.only(bottom: screenHeight * 0.02),
          padding: EdgeInsets.all(screenWidth * 0.04),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
            border: Border.all(
              color: isSelected ? AppColors.gold : Colors.grey.withAlpha(78),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Row(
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
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed:
                        () => _showDeleteDialog(context, provider, member),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isSelected ? 'Approved for activation' : 'Tap to approve',
                    style: TextStyle(
                      color: isSelected ? Colors.green : Colors.white70,
                      fontWeight: FontWeight.w600,
                      fontSize: isTablet ? 14 : 12,
                    ),
                  ),
                  Switch(
                    value: isSelected,
                    activeThumbColor: AppColors.gold,
                    onChanged: (_) => provider.toggleMemberSelection(member.id),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

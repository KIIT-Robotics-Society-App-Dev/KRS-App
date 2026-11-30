import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/search_bar_field.dart';
import '../providers/member_management_provider.dart';
import '../widgets/member_page_widgets.dart';

class ChangeMemberRolePage extends StatefulWidget {
  const ChangeMemberRolePage({super.key});

  @override
  State<ChangeMemberRolePage> createState() => _ChangeMemberRolePageState();
}

class _ChangeMemberRolePageState extends State<ChangeMemberRolePage> {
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

  String _normalizeDesignation(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'member':
        return 'Member';
      case 'asco':
        return 'ASCO';
      case 'coordinator':
        return 'Coordinator';
      case 'lead':
        return 'Lead';
      case 'admin':
        return 'Admin';
      default:
        return 'Member';
    }
  }

  Future<void> _handleSubmit(
    BuildContext context,
    MemberManagementProvider provider,
  ) async {
    final success = await provider.submitDesignationUpdates();
    if (!context.mounted) return;
    await showMemberResultDialog(
      context: context,
      success: success,
      successTitle: 'Success!',
      successMessage: 'Member roles updated successfully!',
      failureTitle: 'Failed',
      failureMessage: provider.error ?? 'Failed to update member roles',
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
              'CHANGE ROLES',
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
                Icons.badge,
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
                options: provider.availableDesignations,
                selectedFilter: provider.selectedFilter,
                onSelected: provider.updateFilter,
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
                                'Update Roles',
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
        final currentDesignation = _normalizeDesignation(member.designation);
        final selectedDesignation =
            provider.memberUpdates[member.id] ?? currentDesignation;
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
                value: selectedDesignation,
                dropdownColor: AppColors.cardDark,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 14 : 12,
                  fontWeight: FontWeight.w600,
                ),
                iconEnabledColor: AppColors.gold,
                items:
                    AppConstants.designations
                        .map(
                          (role) => DropdownMenuItem<String>(
                            value: role,
                            child: Text(role),
                          ),
                        )
                        .toList(),
                onChanged: (newRole) {
                  if (newRole == null) return;
                  if (newRole == currentDesignation) {
                    provider.clearMemberUpdate(member.id);
                  } else {
                    provider.updateMemberField(member.id, newRole);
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

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/managed_member.dart';

Future<void> showMemberResultDialog({
  required BuildContext context,
  required bool success,
  required String successTitle,
  required String successMessage,
  required String failureTitle,
  required String failureMessage,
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
                    color: (success ? Colors.green : Colors.red).withAlpha(51),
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
                  success ? successTitle : failureTitle,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 24 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  success ? successMessage : failureMessage,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: isTablet ? 16 : 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.03),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      if (success && context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: success ? Colors.green : Colors.red,
                      padding: EdgeInsets.symmetric(
                        vertical: isTablet ? 16 : 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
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

class MemberAvatar extends StatelessWidget {
  const MemberAvatar({super.key, required this.member, required this.isTablet});

  final ManagedMember member;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final hasImage = member.image.isNotEmpty;
    final initial = member.name.isNotEmpty ? member.name[0].toUpperCase() : '?';

    return CircleAvatar(
      radius: isTablet ? screenWidth * 0.05 : screenWidth * 0.07,
      backgroundColor: AppColors.gold,
      backgroundImage: hasImage ? NetworkImage(member.image) : null,
      child:
          !hasImage
              ? Text(
                initial,
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: isTablet ? 20 : 16,
                ),
              )
              : null,
    );
  }
}

class MemberFilterChips extends StatelessWidget {
  const MemberFilterChips({
    super.key,
    required this.options,
    required this.selectedFilter,
    required this.onSelected,
    this.uppercaseLabels = false,
  });

  final List<String> options;
  final String selectedFilter;
  final ValueChanged<String> onSelected;
  final bool uppercaseLabels;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
      child: Row(
        children:
            options.map((option) {
              final isSelected = selectedFilter == option;
              final label =
                  uppercaseLabels && option != 'All'
                      ? option.toUpperCase()
                      : option;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? Colors.black : Colors.white,
                      fontSize: isTablet ? 14 : 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: AppColors.gold,
                  backgroundColor: AppColors.cardDark,
                  checkmarkColor: Colors.black,
                  side: BorderSide(
                    color:
                        isSelected ? AppColors.gold : Colors.grey.withAlpha(78),
                  ),
                  onSelected: (_) => onSelected(option),
                ),
              );
            }).toList(),
      ),
    );
  }
}

class MemberSkeletonList extends StatelessWidget {
  const MemberSkeletonList({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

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
              border: Border.all(color: Colors.grey.withAlpha(78), width: 1),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: isTablet ? screenWidth * 0.05 : screenWidth * 0.07,
                  backgroundColor: Colors.grey[300],
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: isTablet ? 20 : 16,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: screenWidth * 0.4,
                        height: isTablet ? 16 : 14,
                        color: Colors.grey[300],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
    );
  }
}

class MemberErrorView extends StatelessWidget {
  const MemberErrorView({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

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
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: isTablet ? 16 : 14,
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.black,
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.08,
                  vertical: 14,
                ),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

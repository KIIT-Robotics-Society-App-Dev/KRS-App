import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/attendance_entities.dart';
import '../providers/attendance_marking_provider.dart';

class MemberAttendanceCard extends StatelessWidget {
  const MemberAttendanceCard({
    super.key,
    required this.member,
    required this.onStatusChanged,
  });

  final Member member;
  final ValueChanged<String> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    return Consumer<AttendanceMarkingProvider>(
      builder: (context, provider, _) {
        final selectedStatus = provider.selectedStatus[member.id] ?? '';
        final isHighlighted = provider.highlightedMembers.contains(member.id);
        final remarkText = provider.remarks[member.id];

        return Container(
          margin: EdgeInsets.only(bottom: screenHeight * 0.02),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
            border: Border.all(
              color: isHighlighted ? Colors.red : AppColors.gold.withAlpha(78),
              width: isHighlighted ? 2 : 1,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: isTablet ? 30 : 25,
                      backgroundColor: AppColors.gold,
                      backgroundImage:
                          member.image.isNotEmpty
                              ? NetworkImage(member.image)
                              : null,
                      child:
                          member.image.isEmpty
                              ? Text(
                                member.name.isNotEmpty
                                    ? member.name[0].toUpperCase()
                                    : 'U',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: isTablet ? 22 : 18,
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
                            member.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isTablet ? 22 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Roll #${member.roll} • ${member.domain}',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: isTablet ? 16 : 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.02),
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _StatusButton(
                            label: 'Present',
                            statusValue: AttendanceStatus.present.value,
                            icon: Icons.check,
                            color: Colors.green,
                            isSelected:
                                selectedStatus ==
                                AttendanceStatus.present.value,
                            onTap: onStatusChanged,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatusButton(
                            label: 'Absent',
                            statusValue: AttendanceStatus.absent.value,
                            icon: Icons.close,
                            color: Colors.red,
                            isSelected:
                                selectedStatus == AttendanceStatus.absent.value,
                            onTap: onStatusChanged,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _StatusButton(
                            label: 'With Reason',
                            statusValue:
                                AttendanceStatus.absentWithReason.value,
                            icon: Icons.edit_note,
                            color: Colors.orange,
                            isSelected:
                                selectedStatus ==
                                AttendanceStatus.absentWithReason.value,
                            onTap: onStatusChanged,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatusButton(
                            label: 'Online',
                            statusValue: AttendanceStatus.presentOnline.value,
                            icon: Icons.language,
                            color: Colors.blue,
                            isSelected:
                                selectedStatus ==
                                AttendanceStatus.presentOnline.value,
                            onTap: onStatusChanged,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (selectedStatus ==
                    AttendanceStatus.absentWithReason.value) ...[
                  SizedBox(height: screenHeight * 0.015),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(screenWidth * 0.03),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(isTablet ? 10 : 8),
                      border: Border.all(color: Colors.orange.withAlpha(78)),
                    ),
                    child: Text(
                      (remarkText != null && remarkText.isNotEmpty)
                          ? 'Reason: $remarkText'
                          : 'Reason: Not specified',
                      style: TextStyle(
                        color: Colors.orange[300],
                        fontSize: isTablet ? 16 : 14,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.label,
    required this.statusValue,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String statusValue;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return InkWell(
      onTap: () => onTap(statusValue),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: isTablet ? 16 : 12,
          horizontal: screenWidth * 0.02,
        ),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withAlpha(38),
          borderRadius: BorderRadius.circular(isTablet ? 10 : 8),
          border: Border.all(
            color: isSelected ? color : color.withAlpha(128),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : color,
              size: isTablet ? 20 : 16,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : color,
                  fontSize: isTablet ? 16 : 12,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

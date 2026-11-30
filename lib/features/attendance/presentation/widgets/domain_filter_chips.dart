import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/attendance_marking_provider.dart';

class DomainFilterChips extends StatelessWidget {
  const DomainFilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Consumer<AttendanceMarkingProvider>(
      builder: (context, provider, _) {
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
          itemCount: provider.availableDomains.length,
          itemBuilder: (context, index) {
            final domain = provider.availableDomains[index];
            final isSelected = provider.selectedDomain == domain;

            return Container(
              margin: EdgeInsets.only(
                right: screenWidth * 0.03,
                bottom: isTablet ? 10 : 8,
              ),
              child: FilterChip(
                label: Text(
                  domain,
                  style: TextStyle(
                    color: isSelected ? Colors.black : AppColors.gold,
                    fontWeight: FontWeight.w600,
                    fontSize: isTablet ? 16 : 14,
                  ),
                ),
                selected: isSelected,
                onSelected: (_) => provider.updateSelectedDomain(domain),
                backgroundColor: AppColors.cardDark,
                selectedColor: AppColors.gold,
                side: const BorderSide(color: AppColors.gold, width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(isTablet ? 24 : 12),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 14 : 10,
                  vertical: isTablet ? 10 : 8,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

class MoMFormSection extends StatelessWidget {
  const MoMFormSection({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
        border: Border.all(color: Colors.grey.withAlpha(78), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isTablet ? 10 : 8),
                decoration: BoxDecoration(
                  color: AppColors.gold.withAlpha(51),
                  borderRadius: BorderRadius.circular(isTablet ? 10 : 8),
                ),
                child: Icon(
                  icon,
                  color: AppColors.gold,
                  size: isTablet ? 22 : 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: isTablet ? 18 : 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: isTablet ? 12 : 10,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.015),
          child,
        ],
      ),
    );
  }
}

class MoMTextField extends StatelessWidget {
  const MoMTextField({super.key, required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return TextFormField(
      controller: controller,
      style: TextStyle(color: Colors.white, fontSize: isTablet ? 16 : 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.grey[400],
          fontSize: isTablet ? 16 : 14,
        ),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isTablet ? 12 : 10),
          borderSide: BorderSide(color: Colors.grey.withAlpha(128)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isTablet ? 12 : 10),
          borderSide: BorderSide(color: Colors.grey.withAlpha(128)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isTablet ? 12 : 10),
          borderSide: const BorderSide(color: AppColors.gold, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: isTablet ? 16 : 12,
          vertical: isTablet ? 16 : 12,
        ),
      ),
      validator:
          (value) =>
              (value == null || value.trim().isEmpty)
                  ? 'This field is required'
                  : null,
    );
  }
}

class MoMDomainSelector extends StatelessWidget {
  const MoMDomainSelector({
    super.key,
    required this.selectedDomains,
    required this.onDomainsChanged,
  });

  final List<String> selectedDomains;
  final ValueChanged<List<String>> onDomainsChanged;

  Future<void> _showDomainDialog(BuildContext context) async {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;
    final tempSelected = List<String>.from(selectedDomains);

    final confirmed = await showDialog<List<String>>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (context, setDialogState) => Dialog(
                  backgroundColor: AppColors.cardDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(isTablet ? 20 : 16),
                  ),
                  child: Container(
                    width: isTablet ? screenWidth * 0.6 : screenWidth * 0.9,
                    constraints: BoxConstraints(maxHeight: screenHeight * 0.7),
                    padding: EdgeInsets.all(screenWidth * 0.06),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.cardDark, Color(0xff0A1A35)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(isTablet ? 20 : 16),
                      border: Border.all(color: AppColors.gold, width: 1),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(isTablet ? 12 : 10),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withAlpha(51),
                                borderRadius: BorderRadius.circular(
                                  isTablet ? 10 : 8,
                                ),
                              ),
                              child: Icon(
                                Icons.category,
                                color: AppColors.gold,
                                size: isTablet ? 24 : 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Select Domains',
                                style: TextStyle(
                                  color: AppColors.gold,
                                  fontSize: isTablet ? 24 : 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.grey.withAlpha(128),
                            ),
                          ),
                          child: Text(
                            '${tempSelected.length} domain(s) selected',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: isTablet ? 14 : 12,
                            ),
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Flexible(
                          child: SingleChildScrollView(
                            child: Column(
                              children:
                                  AppConstants.domains.map((domain) {
                                    final isSelected = tempSelected.contains(
                                      domain,
                                    );
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      decoration: BoxDecoration(
                                        color:
                                            isSelected
                                                ? AppColors.gold.withAlpha(26)
                                                : AppColors.background,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color:
                                              isSelected
                                                  ? AppColors.gold
                                                  : Colors.grey.withAlpha(128),
                                          width: isSelected ? 2 : 1,
                                        ),
                                      ),
                                      child: CheckboxListTile(
                                        title: Text(
                                          domain,
                                          style: TextStyle(
                                            color:
                                                isSelected
                                                    ? AppColors.gold
                                                    : Colors.white,
                                            fontSize: isTablet ? 16 : 14,
                                            fontWeight:
                                                isSelected
                                                    ? FontWeight.w600
                                                    : FontWeight.normal,
                                          ),
                                        ),
                                        value: isSelected,
                                        activeColor: AppColors.gold,
                                        checkColor: Colors.black,
                                        onChanged: (checked) {
                                          setDialogState(() {
                                            if (checked == true) {
                                              tempSelected.add(domain);
                                            } else {
                                              tempSelected.remove(domain);
                                            }
                                          });
                                        },
                                      ),
                                    );
                                  }).toList(),
                            ),
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.grey),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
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
                                onPressed:
                                    () => Navigator.pop(
                                      dialogContext,
                                      tempSelected,
                                    ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.gold,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Done',
                                  style: TextStyle(fontWeight: FontWeight.bold),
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

    if (confirmed != null) {
      onDomainsChanged(confirmed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = MediaQuery.of(context).size.width > 600;

    return GestureDetector(
      onTap: () => _showDomainDialog(context),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(isTablet ? 16 : 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(isTablet ? 12 : 10),
          border: Border.all(
            color:
                selectedDomains.isNotEmpty
                    ? AppColors.gold
                    : Colors.grey.withAlpha(128),
            width: selectedDomains.isNotEmpty ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedDomains.isEmpty
                        ? 'Tap to select domains'
                        : '${selectedDomains.length} domain(s) selected',
                    style: TextStyle(
                      color:
                          selectedDomains.isEmpty
                              ? Colors.grey[400]
                              : AppColors.gold,
                      fontSize: isTablet ? 16 : 14,
                      fontWeight:
                          selectedDomains.isNotEmpty
                              ? FontWeight.w600
                              : FontWeight.normal,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: AppColors.gold,
                  size: isTablet ? 24 : 20,
                ),
              ],
            ),
            if (selectedDomains.isNotEmpty) ...[
              SizedBox(height: screenHeight * 0.01),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children:
                    selectedDomains.map((domain) {
                      return Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 10 : 8,
                          vertical: isTablet ? 6 : 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.gold.withAlpha(51),
                              AppColors.gold.withAlpha(26),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(
                            isTablet ? 12 : 8,
                          ),
                          border: Border.all(color: AppColors.gold, width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              domain,
                              style: TextStyle(
                                color: AppColors.gold,
                                fontSize: isTablet ? 12 : 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.check_circle,
                              color: AppColors.gold,
                              size: isTablet ? 14 : 12,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class MoMMeetingTypeDropdown extends StatelessWidget {
  const MoMMeetingTypeDropdown({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  final String selectedType;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    final effectiveType =
        AppConstants.meetingTypes.contains(selectedType)
            ? selectedType
            : AppConstants.meetingTypes.first;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(isTablet ? 12 : 10),
        border: Border.all(color: Colors.grey.withAlpha(128)),
      ),
      child: DropdownButtonFormField<String>(
        initialValue: effectiveType,
        dropdownColor: AppColors.background,
        style: TextStyle(color: Colors.white, fontSize: isTablet ? 16 : 14),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: isTablet ? 16 : 12,
            vertical: isTablet ? 16 : 12,
          ),
        ),
        iconEnabledColor: AppColors.gold,
        items:
            AppConstants.meetingTypes
                .map(
                  (type) => DropdownMenuItem<String>(
                    value: type,
                    child: Row(
                      children: [
                        const SizedBox(width: 8),
                        Text(
                          type,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 16 : 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
        onChanged: (value) {
          if (value != null) {
            onChanged(value);
          }
        },
      ),
    );
  }
}

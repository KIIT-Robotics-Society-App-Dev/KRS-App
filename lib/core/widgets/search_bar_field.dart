import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class SearchBarField extends StatelessWidget {
  const SearchBarField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.placeholder,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(isTablet ? 18 : 14),
        border: Border.all(color: AppColors.gold.withAlpha(78), width: 1),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: TextStyle(color: Colors.white, fontSize: isTablet ? 18 : 16),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: TextStyle(
            color: Colors.grey[400],
            fontSize: isTablet ? 18 : 16,
            overflow: TextOverflow.ellipsis,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: AppColors.gold,
            size: isTablet ? 28 : 24,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: isTablet ? 20 : 14,
          ),
          suffixIcon:
              controller.text.isNotEmpty
                  ? IconButton(
                    icon: Icon(
                      Icons.clear,
                      color: Colors.grey[400],
                      size: isTablet ? 28 : 24,
                    ),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  )
                  : null,
        ),
      ),
    );
  }
}

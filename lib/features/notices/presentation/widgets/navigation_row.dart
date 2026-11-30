import 'package:material_ui/material_ui.dart';

import 'navigation_button.dart';

class NavigationRow extends StatelessWidget {
  const NavigationRow({
    super.key,
    this.onPrevPressed,
    this.onNextPressed,
    required this.showPrev,
    required this.showNext,
  });

  final VoidCallback? onPrevPressed;
  final VoidCallback? onNextPressed;
  final bool showPrev;
  final bool showNext;

  @override
  Widget build(BuildContext context) {
    if (!showPrev && !showNext) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        mainAxisAlignment:
            (showPrev && showNext)
                ? MainAxisAlignment.spaceBetween
                : (showPrev ? MainAxisAlignment.start : MainAxisAlignment.end),
        children: [
          if (showPrev)
            NavigationButton(
              text: 'PREV',
              icon: Icons.arrow_back,
              onTap: onPrevPressed ?? () {},
            ),
          if (showNext)
            NavigationButton(
              text: 'NEXT',
              icon: Icons.arrow_forward,
              onTap: onNextPressed ?? () {},
            ),
        ],
      ),
    );
  }
}

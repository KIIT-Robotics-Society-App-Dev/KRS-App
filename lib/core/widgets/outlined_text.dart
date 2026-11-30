import 'package:material_ui/material_ui.dart';

/// Outlined glowing display text used on Splash, Login, and SignUp headers.
class OutlinedText extends StatelessWidget {
  const OutlinedText({
    super.key,
    required this.text,
    required this.fontSize,
    this.textColor = const Color(0xff353535),
    this.outlineColor = const Color(0xffE5A122),
  });

  final String text;
  final double fontSize;
  final Color textColor;
  final Color outlineColor;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              height: 1.2,
              foreground:
                  Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = 2.5
                    ..color = outlineColor,
              shadows: [
                Shadow(
                  color: outlineColor.withAlpha(230),
                  blurRadius: 15,
                  offset: Offset.zero,
                ),
                Shadow(
                  color: outlineColor.withAlpha(180),
                  blurRadius: 25,
                  offset: Offset.zero,
                ),
              ],
            ),
          ),
          Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              height: 1.2,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

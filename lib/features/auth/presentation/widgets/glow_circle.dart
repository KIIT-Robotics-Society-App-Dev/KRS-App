import 'dart:ui';

import 'package:material_ui/material_ui.dart';

class GlowCircle extends StatelessWidget {
  const GlowCircle({
    super.key,
    required this.size,
    required this.color,
    required this.blur,
    required this.spread,
    required this.blurSigma,
    this.narrow = false,
  });

  final double size;
  final Color color;
  final double blur;
  final double spread;
  final double blurSigma;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: narrow ? 30 : size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withAlpha(78),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(103),
            blurRadius: blur,
            spreadRadius: spread,
            offset: Offset.zero,
          ),
        ],
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}

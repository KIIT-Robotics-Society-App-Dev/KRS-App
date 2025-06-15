import 'package:flutter/material.dart';

class GeometricPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFA000).withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 0; i < 8; i++) {
      final rect = Rect.fromLTWH(
        size.width * 0.1 + (i * 20),
        size.height * 0.1 + (i * 15),
        size.width * 0.8 - (i * 40),
        size.height * 0.8 - (i * 30),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(15)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
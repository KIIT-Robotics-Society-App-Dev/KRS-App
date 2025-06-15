import 'dart:math' as math;
import 'package:flutter/material.dart';

class AnimatedParticle extends StatefulWidget {
  final int index;

  const AnimatedParticle({Key? key, required this.index}) : super(key: key);

  @override
  State<AnimatedParticle> createState() => _AnimatedParticleState();
}

class _AnimatedParticleState extends State<AnimatedParticle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late double _xOffset;
  late double _yOffset;

  @override
  void initState() {
    super.initState();
    _xOffset = math.Random().nextDouble() * 100 - 50;
    _yOffset = math.Random().nextDouble() * 100 - 50;

    _controller = AnimationController(
      duration: Duration(seconds: 3 + widget.index % 3),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: -1.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final x = (widget.index * 50.0) % screenWidth;
        final y = (widget.index * 50.0) % screenHeight;
        final offsetX = _animation.value * _xOffset;
        final offsetY = _animation.value * _yOffset;

        return Positioned(
          left: x + offsetX,
          top: y + offsetY,
          child: Container(
            width: 3,
            height: 3,
            decoration: BoxDecoration(
              color: const Color(0xFFFFA000).withOpacity(0.4),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
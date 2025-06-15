import 'dart:math' as math;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../providers/profilemodel.dart';
import '../widgets/profile/top_bar.dart';
import '../widgets/profile/bottom_nav_bar.dart';
import '../widgets/profile/profile_card_front.dart';
import '../widgets/profile/profile_card_back.dart';
import '../widgets/profile/animated_particle.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _hoverController;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _shadowAnimation;

  double _gyroX = 0.0;
  double _gyroY = 0.0;
  double _tiltX = 0.0;
  double _tiltY = 0.0;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startGyroscope();
  }

  void _initializeAnimations() {
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _rotationAnimation = Tween<double>(begin: 0.0, end: math.pi).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.easeInOutBack),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );

    _shadowAnimation = Tween<double>(begin: 0.3, end: 0.6).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );
  }

  void _startGyroscope() {
    _gyroscopeSubscription = gyroscopeEvents.listen((GyroscopeEvent event) {
      const double filterFactor = 0.2;
      setState(() {
        _gyroX = _gyroX * (1 - filterFactor) + event.x * filterFactor;
        _gyroY = _gyroY * (1 - filterFactor) + event.y * filterFactor;
        _tiltX = (_tiltX * 0.8) + _gyroY * 0.2;
        _tiltY = (_tiltY * 0.8) + _gyroX * 0.2;
      });
    });
  }

  void _rotateCard() {
    final profileData = Provider.of<ProfileModel>(context, listen: false);
    if (_rotationController.isCompleted) {
      _rotationController.reverse();
    } else {
      _rotationController.forward();
    }
    profileData.flipCard();
  }

  Matrix4 _getTiltMatrix() {
    return Matrix4.identity()
      ..setEntry(3, 2, 0.002)
      ..rotateX(_tiltX * 0.4)
      ..rotateY(_tiltY * 0.4);
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _hoverController.dispose();
    _gyroscopeSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;

    return Consumer<ProfileModel>(
      builder: (context, profileData, _) {
        return Scaffold(
          body: Container(
            width: screenWidth,
            height: screenHeight,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF040E1E),
                  const Color(0xFF1A2435),
                  const Color(0xFF040E1E),
                ],
              ),
            ),
            child: Stack(
              children: [
                ...List.generate(20, (index) => AnimatedParticle(index: index)),
                SafeArea(
                  child: Column(
                    children: [
                      const TopBar(),
                      Expanded(
                        child: Center(
                          child: GestureDetector(
                            onTap: _rotateCard,
                            onTapDown: (_) => _hoverController.forward(),
                            onTapUp: (_) => _hoverController.reverse(),
                            onTapCancel: () => _hoverController.reverse(),
                            child: AnimatedBuilder(
                              animation: Listenable.merge([
                                _rotationAnimation,
                                _scaleAnimation,
                                _shadowAnimation,
                              ]),
                              builder: (context, child) {
                                return Transform(
                                  transform: _getTiltMatrix(),
                                  alignment: Alignment.center,
                                  child: Transform.scale(
                                    scale: _scaleAnimation.value,
                                    child: Transform(
                                      alignment: Alignment.center,
                                      transform: Matrix4.identity()
                                        ..setEntry(3, 2, 0.001)
                                        ..rotateY(_rotationAnimation.value),
                                      child: Container(
                                        width: screenWidth * 0.85,
                                        height: screenHeight * 0.6,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(25),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFFFA000)
                                                  .withOpacity(_shadowAnimation.value),
                                              blurRadius: 30,
                                              spreadRadius: 5,
                                              offset: const Offset(0, 10),
                                            ),
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.3),
                                              blurRadius: 20,
                                              spreadRadius: 2,
                                              offset: const Offset(0, 15),
                                            ),
                                          ],
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(25),
                                          child: _rotationAnimation.value < math.pi / 2
                                              ? ProfileCardFront(
                                                  width: screenWidth,
                                                  height: screenHeight,
                                                  profileData: profileData,
                                                  tiltX: _tiltX,
                                                  tiltY: _tiltY,
                                                )
                                              : ProfileCardBack(
                                                  width: screenWidth,
                                                  height: screenHeight,
                                                  profileData: profileData,
                                                  tiltX: _tiltX,
                                                  tiltY: _tiltY,
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      BottomNavBar(profileData: profileData),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
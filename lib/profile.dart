import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (context) => ProfileModel(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        ),
        home: const ProfileScreen(),
      ),
    ),
  );
}

class ProfileModel extends ChangeNotifier {
  String? name;
  String? domain;
  String? email;
  String? profileImage;
  bool isDarkMode = true;
  int currentIndex = 2;
  bool isFlipped = false;

  ProfileModel() {
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    name = prefs.getString('name') ?? 'Saswat Ranjan Behera';
    domain = prefs.getString('domain') ?? 'App Dev';
    email = prefs.getString('email') ?? 'krsmember@kiit.ac.in';
    profileImage = prefs.getString('image') ??
        'https://krs.kiit.ac.in/_next/image?url=%2F_next%2Fstatic%2Fmedia%2FKRS.31bc350a.png&w=384&q=75';
    notifyListeners();
  }

  void updateCurrentIndex(int index) {
    currentIndex = index;
    notifyListeners();
  }

  void toggleTheme() {
    isDarkMode = !isDarkMode;
    notifyListeners();
  }

  void flipCard() {
    isFlipped = !isFlipped;
    notifyListeners();
  }
}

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

  // Gyroscope variables
  double _gyroX = 0.0;
  double _gyroY = 0.0;
  double _tiltX = 0.0;
  double _tiltY = 0.0;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;

  @override
  void initState() {
    super.initState();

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

    // Start gyroscope listening
    _startGyroscope();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _startAutoRotation();
      }
    });
  }

  void _startGyroscope() {
    _gyroscopeSubscription = gyroscopeEvents.listen((GyroscopeEvent event) {
      // Smooth the gyroscope values using a low-pass filter
      const double filterFactor = 0.2;
      setState(() {
        _gyroX = _gyroX * (1 - filterFactor) + event.x * filterFactor;
        _gyroY = _gyroY * (1 - filterFactor) + event.y * filterFactor;
        
        // Convert gyroscope data to tilt angles (in radians)
        _tiltX = (_tiltX * 0.8) + _gyroY * 0.2;
        _tiltY = (_tiltY * 0.8) + _gyroX * 0.2;
      });
    });
  }

  void _startAutoRotation() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _rotateCard();
        _startAutoRotation();
      }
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

  @override
  void dispose() {
    _rotationController.dispose();
    _hoverController.dispose();
    _gyroscopeSubscription?.cancel();
    super.dispose();
  }

  // Create a matrix for 3D tilt effect based on gyroscope data
  Matrix4 _getTiltMatrix() {
    return Matrix4.identity()
      ..setEntry(3, 2, 0.002) // Perspective
      ..rotateX(_tiltX * 0.4) // Reduce sensitivity for X axis
      ..rotateY(_tiltY * 0.4); // Reduce sensitivity for Y axis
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
                      _buildTopBar(),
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
                                      transform:
                                          Matrix4.identity()
                                            ..setEntry(3, 2, 0.001)
                                            ..rotateY(_rotationAnimation.value),
                                      child: Container(
                                        width: screenWidth * 0.85,
                                        height: screenHeight * 0.6,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(25),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(
                                                0xFFFFA000,
                                              ).withOpacity(
                                                _shadowAnimation.value,
                                              ),
                                              blurRadius: 30,
                                              spreadRadius: 5,
                                              offset: const Offset(0, 10),
                                            ),
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.3,
                                              ),
                                              blurRadius: 20,
                                              spreadRadius: 2,
                                              offset: const Offset(0, 15),
                                            ),
                                          ],
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(25),
                                          child:
                                              _rotationAnimation.value <
                                                      math.pi / 2
                                                  ? _buildFrontCard(
                                                    screenWidth,
                                                    screenHeight,
                                                    profileData,
                                                  )
                                                  : _buildBackCard(
                                                    screenWidth,
                                                    screenHeight,
                                                    profileData,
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
                      _buildBottomNavBar(profileData),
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

  Widget _buildFrontCard(
    double width,
    double height,
    ProfileModel profileData,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1A2435),
            const Color(0xFF2D3748),
            const Color(0xFF1A2435),
          ],
        ),
        border: Border.all(
          color: const Color(0xFFFFA000).withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Stack(
        children: [
          // Apply gyroscope effect to background pattern
          Transform(
            transform: Matrix4.identity()
              ..translate(_tiltY * 10, _tiltX * 10),
            child: CustomPaint(
              size: Size(width, height),
              painter: GeometricPatternPainter(),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Apply gyroscope effect to profile image
                Transform(
                  transform: Matrix4.identity()
                    ..translate(_tiltY * 5, _tiltX * 5),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFA000).withOpacity(0.8),
                          blurRadius: 25,
                          spreadRadius: 8,
                        ),
                        BoxShadow(
                          color: const Color(0xFFFFA000).withOpacity(0.4),
                          blurRadius: 50,
                          spreadRadius: 15,
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: width * 0.12,
                      backgroundColor: const Color(0xFFFFA000),
                      child: CircleAvatar(
                        radius: width * 0.11,
                        backgroundImage: NetworkImage(
                          profileData.profileImage ??
                              'https://krs.kiit.ac.in/_next/image?url=%2F_next%2Fstatic%2Fmedia%2FKRS.31bc350a.png&w=384&q=75',
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: height * 0.03),

                ShaderMask(
                  shaderCallback:
                      (bounds) => const LinearGradient(
                        colors: [Color(0xFFFFA000), Color(0xFFFFD700)],
                      ).createShader(bounds),
                  child: Text(
                    profileData.name ?? 'Name',
                    style: GoogleFonts.inter(
                      fontSize: width * 0.055,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                SizedBox(height: height * 0.01),

                Text(
                  profileData.domain != null 
                    ? '${profileData.domain} Team'
                    : 'Domain Team',
                  style: GoogleFonts.inter(
                    fontSize: width * 0.04,
                    color: Colors.grey[300],
                    letterSpacing: 1.2,
                  ),
                ),

                SizedBox(height: height * 0.01),
                
                // Apply gyroscope effect to email row
                Transform(
                  transform: Matrix4.identity()
                    ..translate(_tiltY * 2, _tiltX * 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [Color(0xFFFFA000), Color(0xFFFFD700)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(bounds),
                        blendMode: BlendMode.srcIn,
                        child: Icon(Icons.email_rounded, size: width * 0.05),
                      ),
                      SizedBox(width: width * 0.01),
                      ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [Color(0xFFFFA000), Color(0xFFFFD700)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(bounds),
                        blendMode: BlendMode.srcIn,
                        child: Text(
                          profileData.email ?? 'krsmember@kiit.ac.in',
                          style: GoogleFonts.inter(
                            fontSize: width * 0.04,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: height * 0.04),

                // Apply gyroscope effect to stats section
                Transform(
                  transform: Matrix4.identity()
                    ..translate(_tiltY * 3, _tiltX * 3),
                  child: _buildEnhancedStatsSection(width),
                ),

                const Spacer(),

                Transform(
                  transform: Matrix4.identity()
                    ..translate(_tiltY * 1, _tiltX * 1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.touch_app,
                        color: const Color(0xFFFFA000).withOpacity(0.7),
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Tap to flip',
                        style: GoogleFonts.inter(
                          color: const Color(0xFFFFA000).withOpacity(0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackCard(double width, double height, ProfileModel profileData) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            const Color(0xFF2D3748),
            const Color(0xFF1A2435),
            const Color(0xFF2D3748),
          ],
        ),
        border: Border.all(
          color: const Color(0xFFFFA000).withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()..rotateY(math.pi),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform(
                transform: Matrix4.identity()
                  ..translate(_tiltY * 5, _tiltX * 5),
                child: Icon(
                  Icons.code,
                  color: const Color(0xFFFFA000),
                  size: width * 0.15,
                ),
              ),

              SizedBox(height: height * 0.03),

              Transform(
                transform: Matrix4.identity()
                  ..translate(_tiltY * 2, _tiltX * 2),
                child: Text(
                  'Skills & Expertise',
                  style: GoogleFonts.inter(
                    fontSize: width * 0.05,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              SizedBox(height: height * 0.04),

              Transform(
                transform: Matrix4.identity()
                  ..translate(_tiltY * 3, _tiltX * 3),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildSkillChip('Flutter'),
                    _buildSkillChip('Dart'),
                    _buildSkillChip('Firebase'),
                    _buildSkillChip('UI/UX'),
                    _buildSkillChip('Git'),
                    _buildSkillChip('API'),
                  ],
                ),
              ),

              SizedBox(height: height * 0.04),

              Transform(
                transform: Matrix4.identity()
                  ..translate(_tiltY * 4, _tiltX * 4),
                child: Row(
                  children: [
                    Flexible(child: _buildGlowButton('Edit', Icons.edit)),
                    const SizedBox(width: 10),
                    Flexible(child: _buildGlowButton('Share', Icons.share)),
                  ],
                ),
              ),

              const Spacer(),

              Transform(
                transform: Matrix4.identity()
                  ..translate(_tiltY * 1, _tiltX * 1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.flip,
                      color: const Color(0xFFFFA000).withOpacity(0.7),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Tap to flip back',
                      style: GoogleFonts.inter(
                        color: const Color(0xFFFFA000).withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkillChip(String skill) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFFA000).withOpacity(0.8),
            const Color(0xFFFFD700).withOpacity(0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFA000).withOpacity(0.3),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Text(
        skill,
        style: GoogleFonts.inter(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildGlowButton(String text, IconData icon) {
    return Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFA000).withOpacity(0.4),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1A2435),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFFFA000)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFFFFA000), size: 14),
            const SizedBox(width: 4),
            Text(
              text,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedStatsSection(double width) {
    return Container(
      width: width * 0.8,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFFFA000).withOpacity(0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFA000).withOpacity(0.2),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildEnhancedStatItem('158', 'Projects'),
          _buildVerticalDivider(),
          _buildEnhancedStatItem('2.4k', 'Followers'),
          _buildVerticalDivider(),
          _buildEnhancedStatItem('532', 'Following'),
        ],
      ),
    );
  }

  Widget _buildEnhancedStatItem(String value, String label) {
    return Column(
      children: [
        ShaderMask(
          shaderCallback:
              (bounds) => const LinearGradient(
                colors: [Color(0xFFFFA000), Color(0xFFFFD700)],
              ).createShader(bounds),
          child: Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[300]),
        ),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      height: 35,
      width: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            const Color(0xFFFFA000).withOpacity(0.5),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFA000).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.mail,
                  color: Color(0xFFFFA000),
                  size: 24,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Profile',
                style: GoogleFonts.inter(
                  color: const Color(0xFFFFA000),
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFA000).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.settings,
              color: Color(0xFFFFA000),
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar(ProfileModel profileData) {
    return Container(
      height: 80,
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF1A2435), const Color(0xFF2D3748)],
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: const Color(0xFFFFA000).withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFA000).withOpacity(0.2),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(Icons.home, 0, profileData),
          _buildNavItem(Icons.apps, 1, profileData),
          _buildNavItem(Icons.person, 2, profileData),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index, ProfileModel profileData) {
    final isSelected = profileData.currentIndex == index;

    return GestureDetector(
      onTap: () => profileData.updateCurrentIndex(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          gradient:
              isSelected
                  ? const LinearGradient(
                    colors: [Color(0xFFFFA000), Color(0xFFFFD700)],
                  )
                  : null,
          borderRadius: BorderRadius.circular(25),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: const Color(0xFFFFA000).withOpacity(0.5),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ]
                  : null,
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.white : const Color(0xFFFFA000),
          size: 24,
        ),
      ),
    );
  }
}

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

    _animation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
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

class GeometricPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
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
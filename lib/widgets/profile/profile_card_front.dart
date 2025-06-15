import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:krs_app/providers/profilemodel.dart';
import 'package:krs_app/widgets/profile/geometric_pattern_painter.dart';

class ProfileCardFront extends StatelessWidget {
  final double width;
  final double height;
  final ProfileModel profileData;
  final double tiltX;
  final double tiltY;

  const ProfileCardFront({
    super.key,
    required this.width,
    required this.height,
    required this.profileData,
    required this.tiltX,
    required this.tiltY,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A2435),
            Color(0xFF2D3748),
            Color(0xFF1A2435),
          ],
        ),
        border: Border.all(
          color: const Color(0xFFFFA000).withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Stack(
        children: [
          Transform(
            transform: Matrix4.identity()..translate(tiltY * 10, tiltX * 10),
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
                Transform(
                  transform: Matrix4.identity()..translate(tiltY * 5, tiltX * 5),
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
                  shaderCallback: (bounds) => const LinearGradient(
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
                Transform(
                  transform: Matrix4.identity()..translate(tiltY * 2, tiltX * 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [Color(0xFFFFA000), Color(0xFFFFD700)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(bounds),
                        blendMode: BlendMode.srcIn,
                        child: Icon(Icons.email_rounded, size: width * 0.05),
                      ),
                      SizedBox(width: width * 0.01),
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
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
                Transform(
                  transform: Matrix4.identity()..translate(tiltY * 3, tiltX * 3),
                  child: _buildEnhancedStatsSection(width),
                ),
                const Spacer(),
                Transform(
                  transform: Matrix4.identity()..translate(tiltY * 1, tiltX * 1),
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
          shaderCallback: (bounds) => const LinearGradient(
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
}
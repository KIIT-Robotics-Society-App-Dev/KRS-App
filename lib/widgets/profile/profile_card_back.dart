import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:krs_app/providers/profilemodel.dart';

class ProfileCardBack extends StatelessWidget {
  final double width;
  final double height;
  final ProfileModel profileData;
  final double tiltX;
  final double tiltY;

  const ProfileCardBack({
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
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF2D3748),
            Color(0xFF1A2435),
            Color(0xFF2D3748),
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
                transform: Matrix4.identity()..translate(tiltY * 5, tiltX * 5),
                child: Icon(
                  Icons.code,
                  color: const Color(0xFFFFA000),
                  size: width * 0.15,
                ),
              ),
              SizedBox(height: height * 0.03),
              Transform(
                transform: Matrix4.identity()..translate(tiltY * 2, tiltX * 2),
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
                transform: Matrix4.identity()..translate(tiltY * 3, tiltX * 3),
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
                transform: Matrix4.identity()..translate(tiltY * 4, tiltX * 4),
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
                transform: Matrix4.identity()..translate(tiltY * 1, tiltX * 1),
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
}
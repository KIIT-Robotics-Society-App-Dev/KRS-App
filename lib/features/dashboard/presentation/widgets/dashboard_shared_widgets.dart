import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../pages/info_page.dart';
import 'animated_language_text.dart';

const List<String> dashboardGreetingSubtitles = [
  'What would you like to do today?',
  'आज आप क्या करना पसंद करेंगे?',
  'अद्य भवान् किमर्थं कर्तुम् इच्छति?',
  'আপনি আজ কি করতে চান?',
  'మీరు ఈ రోజు ఏమి చేయాలనుకుంటున్నారు?',
  'ଆପଣ ଆଜି କଣ କରିବାକୁ ଚାହାଁଛନ୍ତି?',
  'तपाईं आज के गर्न चाहनुहुन्छ?',
  'ਤੁਸੀਂ ਅੱਜ ਕੀ ਕਰਨਾ ਚਾਹੁੰਦੇ ਹੋ?',
  'तुम्हाला आज काय करायचं आहे?',
  'Aji apuni ki koribole mon ase?',
  'আপুনি আজি কি কৰিব বিচাৰে?',
];

class DashboardAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DashboardAppBar({super.key, required this.isTablet});

  final bool isTablet;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 5);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(20),
        bottomRight: Radius.circular(20),
      ),
      child: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: isTablet ? 110 : 55,
              height: isTablet ? 130 : 65,
              padding: const EdgeInsets.all(4),
              child: Image.asset('assets/logo.png', fit: BoxFit.contain),
            ),
            Container(
              width: isTablet ? 140 : 75,
              height: isTablet ? 200 : 100,
              padding: const EdgeInsets.all(3),
              child: SvgPicture.asset(
                'assets/kiitlogo.svg',
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
                fit: BoxFit.contain,
                placeholderBuilder:
                    (_) => Container(
                      color: Colors.white.withValues(alpha: 0.2),
                      child: Icon(
                        Icons.image,
                        color: Colors.white,
                        size: isTablet ? 20 : 16,
                      ),
                    ),
              ),
            ),
            const SizedBox(width: 2),
            Container(
              width: isTablet ? 40 : 55,
              height: isTablet ? 30 : 65,
              padding: const EdgeInsets.all(4),
              child: Image.asset('assets/ksac.png', fit: BoxFit.contain),
            ),
            const SizedBox(width: 4),
          ],
        ),
        backgroundColor: AppColors.gold,
        elevation: 0,
        toolbarHeight: isTablet ? 70 : 56,
        actions: [
          GestureDetector(
            onTap:
                () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(builder: (_) => const InfoPage()),
                ),
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: EdgeInsets.all(isTablet ? 10 : 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(isTablet ? 10 : 8),
              ),
              child: Icon(
                Icons.info_outline,
                color: Colors.white,
                size: isTablet ? 28 : 24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardGreetingHeader extends StatelessWidget {
  const DashboardGreetingHeader({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    return Row(
      children: [
        Container(
          width: isTablet ? 40 : 80,
          height: isTablet ? 30 : 80,
          padding: const EdgeInsets.all(4),
          child: Image.asset('assets/robot1.png', fit: BoxFit.contain),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, $name!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 32 : screenWidth * 0.065,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
              SizedBox(height: screenHeight * 0.008),
              const AnimatedLanguageText(
                texts: dashboardGreetingSubtitles,
                typingSpeed: Duration(milliseconds: 50),
                pauseDuration: Duration(seconds: 2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DashboardMenuCard extends StatelessWidget {
  const DashboardMenuCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(screenWidth * 0.05),
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
          border: Border.all(
            color: AppColors.gold.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(screenWidth * 0.03),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
              ),
              child: Icon(
                icon,
                color: AppColors.gold,
                size: isTablet ? 30 : 24,
              ),
            ),
            SizedBox(width: screenWidth * 0.04),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize:
                          isTablet ? screenWidth * 0.06 : screenWidth * 0.048,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.005),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: isTablet ? 16 : screenWidth * 0.04,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: AppColors.gold,
              size: isTablet ? 20 : 16,
            ),
          ],
        ),
      ),
    );
  }
}

class AppBottomNavShell extends StatelessWidget {
  const AppBottomNavShell({
    super.key,
    required this.screens,
    required this.currentIndex,
    required this.onTabSelected,
  });

  final List<Widget> screens;
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;
    final safeIndex =
        (currentIndex >= 0 && currentIndex < screens.length) ? currentIndex : 0;

    return Scaffold(
      body: screens[safeIndex],
      bottomNavigationBar: Container(
        height: isTablet ? screenHeight * 0.1 : screenHeight * 0.11,
        decoration: const BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        padding: EdgeInsets.symmetric(
          vertical: isTablet ? 15 : 10,
          horizontal: screenWidth * 0.05,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavItem(
              index: 0,
              image: 'assets/home.svg',
              isSelected: safeIndex == 0,
              screenHeight: screenHeight,
              isTablet: isTablet,
            ),
            _buildNavItem(
              index: 1,
              image: 'assets/mail-notification.svg',
              isSelected: safeIndex == 1,
              screenHeight: screenHeight,
              isTablet: isTablet,
            ),
            _buildNavItem(
              index: 2,
              image: 'assets/profile.svg',
              isSelected: safeIndex == 2,
              screenHeight: screenHeight,
              isTablet: isTablet,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String image,
    required bool isSelected,
    required double screenHeight,
    required bool isTablet,
  }) {
    return InkWell(
      onTap: () => onTabSelected(index),
      child: Container(
        padding: EdgeInsets.all(isTablet ? 18 : 13),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(isTablet ? 12 : 10),
        ),
        child: SvgPicture.asset(
          image,
          height: isTablet ? screenHeight * 0.05 : screenHeight * 0.04,
          width: isTablet ? screenHeight * 0.05 : screenHeight * 0.04,
          colorFilter: ColorFilter.mode(
            isSelected ? Colors.black : AppColors.gold,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}

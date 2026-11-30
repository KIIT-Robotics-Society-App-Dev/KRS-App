import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/outlined_text.dart';
import '../providers/auth_provider.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, this.animationDuration});

  final Duration? animationDuration;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _titleSlideAnimation;
  late final Animation<Offset> _taglineSlideAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _progressAnimation;
  String _nextRoute = AppRoutes.login;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration ?? const Duration(milliseconds: 3000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );
    _titleSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutQuad),
      ),
    );
    _taglineSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.7, curve: Curves.easeOutQuad),
      ),
    );
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.7, curve: Curves.elasticOut),
      ),
    );
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_controller);

    _startSplashSequence();
  }

  Future<void> _startSplashSequence() async {
    try {
      final authProvider = context.read<AuthProvider>();
      final result = await authProvider.checkAuthStatus();

      final user = result.dataOrNull;
      if (user != null) {
        if (user.status == 'pending') {
          _nextRoute = AppRoutes.waiting;
        } else if (user.status == 'active') {
          _nextRoute = user.isAdmin ? AppRoutes.adminMain : AppRoutes.main;
        } else {
          await authProvider.logout();
          _nextRoute = AppRoutes.login;
        }
      } else {
        _nextRoute = AppRoutes.login;
      }
    } catch (_) {
      _nextRoute = AppRoutes.login;
    }

    if (!mounted) return;
    await _controller.forward();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed(_nextRoute);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final h = size.height;
    final w = size.width;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.cardDark, AppColors.blue],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SlideTransition(
                  position: _titleSlideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: OutlinedText(
                      text: 'KIIT ROBOTICS',
                      fontSize: w * 0.11,
                      textColor: const Color(0xFFEEBE65),
                      outlineColor: AppColors.gold,
                    ),
                  ),
                ),
                SlideTransition(
                  position: _titleSlideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: OutlinedText(
                      text: 'SOCIETY',
                      fontSize: w * 0.11,
                      textColor: const Color(0xFFEEBE65),
                      outlineColor: AppColors.gold,
                    ),
                  ),
                ),
                SizedBox(height: h * 0.04),
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFFFD700),
                          width: 3,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xFFFFD700),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: h * 0.1,
                        backgroundColor: Colors.transparent,
                        child: const Image(
                          image: AssetImage('assets/logo.png'),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                SlideTransition(
                  position: _taglineSlideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Ideas ',
                          style: TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 22,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        Icon(
                          Icons.lightbulb,
                          color: Color(0xFFFFD700),
                          size: 30,
                        ),
                        Text(
                          ' that Enlighten',
                          style: TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 22,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: h * 0.08),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: w * 0.2),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      return Column(
                        children: [
                          LinearProgressIndicator(
                            backgroundColor: Colors.black,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFFFFD700),
                            ),
                            value: _progressAnimation.value,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'INITIALIZING...',
                            style: TextStyle(
                              color: Color(0xFFFFD700),
                              fontSize: 18,
                              letterSpacing: 1.5,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

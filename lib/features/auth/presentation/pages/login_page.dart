import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/outlined_text.dart';
import '../../domain/entities/auth_user.dart';
import '../providers/auth_provider.dart';
import '../widgets/forgot_password_sheet.dart';
import '../widgets/glow_circle.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.authProvider});

  final AuthProvider? authProvider;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  AuthProvider get _authProvider =>
      widget.authProvider ?? context.read<AuthProvider>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    final loader = context.read<LoaderProvider>();
    loader.showLoader(context);

    final result = await _authProvider.login(
      email: _emailController.text,
      password: _passwordController.text,
    );

    loader.hideLoader();
    if (!mounted) return;

    await result.fold(
      onFailure: (_) => ToastHelper.error('Invalid Credentials', long: false),
      onSuccess: (user) async {
        await ToastHelper.success('Login Successful');
        if (!mounted) return;
        await _navigateByUserStatus(user);
      },
    );
  }

  Future<void> _googleSignIn() async {
    final loader = context.read<LoaderProvider>();
    loader.showLoader(context);

    final result = await _authProvider.signInWithGoogle();

    loader.hideLoader();
    if (!mounted) return;

    await result.fold(
      onFailure: (failure) async {
        if (failure is CancelledFailure) {
          await ToastHelper.show(
            failure.message,
            backgroundColor: Colors.orange,
          );
        } else {
          await ToastHelper.error(
            failure.message.isNotEmpty
                ? failure.message
                : 'Google Sign-In Failed',
            long: false,
          );
        }
      },
      onSuccess: (user) async {
        await ToastHelper.success('Google Sign-In Successful');
        if (!mounted) return;
        FocusScope.of(context).unfocus();
        await _navigateByUserStatus(user);
      },
    );
  }

  Future<void> _navigateByUserStatus(AuthUser user) async {
    if (user.status == 'pending') {
      await Navigator.pushReplacementNamed(context, AppRoutes.waiting);
    } else if (user.status == 'active') {
      final route = user.isAdmin ? AppRoutes.adminMain : AppRoutes.main;
      await Navigator.pushNamedAndRemoveUntil(context, route, (_) => false);
    } else {
      await ToastHelper.error(
        'Your account has been deactivated. Contact admin.',
      );
    }
  }

  void _showForgotPasswordBottomSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ForgotPasswordSheet(authProvider: widget.authProvider),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(toolbarHeight: 0, backgroundColor: AppColors.background),
        body: Stack(
          children: [
            const Positioned.fill(child: SizedBox.shrink()),
            const Positioned(
              left: -40,
              bottom: -30,
              child: GlowCircle(
                size: 140,
                color: AppColors.goldGlow,
                blur: 80,
                spread: 30,
                blurSigma: 50,
              ),
            ),
            Positioned(
              right: -60,
              bottom: height * 0.4,
              child: const GlowCircle(
                size: 160,
                color: AppColors.goldGlow,
                blur: 70,
                spread: 25,
                blurSigma: 40,
              ),
            ),
            const Positioned(
              right: 10,
              bottom: 20,
              child: GlowCircle(
                size: 120,
                color: AppColors.goldGlow,
                blur: 30,
                spread: 30,
                blurSigma: 20,
                narrow: true,
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: width * 0.05,
                  right: width * 0.05,
                  bottom: height * 0.05,
                ),
                child: Column(
                  children: [
                    SizedBox(height: height * 0.06),
                    Center(
                      child: Column(
                        children: [
                          OutlinedText(
                            text: 'KIIT ROBOTICS',
                            fontSize: width * 0.10,
                          ),
                          OutlinedText(text: 'SOCIETY', fontSize: width * 0.10),
                        ],
                      ),
                    ),
                    SizedBox(height: height * 0.08),
                    Container(
                      padding: EdgeInsets.all(width * 0.05),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(53),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Center(
                            child: Text(
                              'Welcome!',
                              style: TextStyle(
                                color: AppColors.gold,
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(height: height * 0.03),
                          const Text(
                            'Email',
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                          SizedBox(height: height * 0.01),
                          _buildTextField(
                            Icons.person,
                            'Email',
                            _emailController,
                          ),
                          SizedBox(height: height * 0.025),
                          const Text(
                            'Password',
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                          SizedBox(height: height * 0.01),
                          _buildTextField(
                            Icons.key,
                            'Password',
                            _passwordController,
                            obscureText: true,
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed:
                                  () => _showForgotPasswordBottomSheet(context),
                              child: const Text(
                                'Forgot Password?',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: height * 0.025),
                          Container(
                            width: double.infinity,
                            height: height * 0.06,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: const LinearGradient(
                                colors: [AppColors.blue, AppColors.gold],
                              ),
                            ),
                            child: TextButton(
                              onPressed: _login,
                              child: const Text(
                                'Log In',
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: height * 0.03),
                          Center(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: AppColors.gold,
                                  width: 2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(50),
                                ),
                              ),
                              onPressed: _googleSignIn,
                              icon: SvgPicture.asset(
                                'assets/ggl.svg',
                                width: width * 0.06,
                                height: width * 0.06,
                              ),
                              label: const Text(
                                'Continue with Google',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                          SizedBox(height: height * 0.02),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'New to KRS Workspace?',
                                style: TextStyle(color: Colors.white),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.signup,
                                  );
                                },
                                child: const Text(
                                  'SignUp',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    IconData icon,
    String hintText,
    TextEditingController controller, {
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      cursorColor: Colors.white,
      obscureText: obscureText ? _obscurePassword : false,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.transparent,
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white),
        suffixIcon:
            obscureText
                ? IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                )
                : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.gold, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
    );
  }
}

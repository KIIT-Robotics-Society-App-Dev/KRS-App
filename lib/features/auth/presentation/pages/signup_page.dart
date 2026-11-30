import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/outlined_text.dart';
import '../widgets/glow_circle.dart';
import 'signup_details_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      await ToastHelper.error('All Fields are required!');
      return;
    }

    if (!Validators.isValidUniversityEmail(email)) {
      await ToastHelper.error('Error : Email must belong to university email');
      return;
    }

    final passwordError = Validators.validatePassword(password);
    if (passwordError != null) {
      await ToastHelper.error(passwordError);
      return;
    }

    if (password != confirmPassword) {
      await ToastHelper.error(
        "Error : Password and Confirm Passwords didn't match",
      );
      return;
    }

    if (!mounted) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => SignUpDetailsPage(email: email, pass: password),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = MediaQuery.sizeOf(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(toolbarHeight: 0, backgroundColor: AppColors.background),
        body: SafeArea(
          child: Stack(
            children: [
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
                bottom: s.height * 0.4,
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
                    left: s.width * 0.05,
                    right: s.width * 0.05,
                    bottom: s.height * 0.05,
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: s.height * 0.05),
                      Center(
                        child: Column(
                          children: [
                            OutlinedText(
                              text: 'KIIT ROBOTICS',
                              fontSize: s.width * 0.10,
                            ),
                            OutlinedText(
                              text: 'SOCIETY',
                              fontSize: s.width * 0.10,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: s.height * 0.08),
                      Container(
                        padding: EdgeInsets.all(s.width * 0.05),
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
                            SizedBox(height: s.height * 0.03),
                            const Text(
                              'Email',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: s.height * 0.01),
                            _buildTextField(
                              Icons.mail_outline_rounded,
                              'example@kiit.ac.in',
                              _emailController,
                            ),
                            SizedBox(height: s.height * 0.025),
                            const Text(
                              'Password',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: s.height * 0.01),
                            _buildTextField(
                              Icons.key_rounded,
                              '●●●●●●●●',
                              _passwordController,
                              obscureText: true,
                              isObscured: _obscurePassword,
                              onToggleObscure: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            SizedBox(height: s.height * 0.025),
                            const Text(
                              'Confirm Password',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: s.height * 0.01),
                            _buildTextField(
                              Icons.key_rounded,
                              '●●●●●●●●',
                              _confirmPasswordController,
                              obscureText: true,
                              isObscured: _obscureConfirmPassword,
                              onToggleObscure: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                            ),
                            const Padding(
                              padding: EdgeInsets.only(top: 8.0),
                              child: Text(
                                'Password must contain:\n'
                                '• At least 8 characters\n'
                                '• One uppercase letter (A-Z)\n'
                                '• One lowercase letter (a-z)\n'
                                '• One digit (0-9)\n'
                                '• One special character (!@#\$%^&*)',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            SizedBox(height: s.height * 0.035),
                            Container(
                              width: double.infinity,
                              height: s.height * 0.06,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                gradient: const LinearGradient(
                                  colors: [AppColors.blue, AppColors.gold],
                                ),
                              ),
                              child: TextButton(
                                onPressed: _signup,
                                child: const Text(
                                  'Sign Up',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: s.height * 0.02),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Existing User?',
                                  style: TextStyle(color: Colors.white),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text(
                                    'LogIn',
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
      ),
    );
  }

  Widget _buildTextField(
    IconData icon,
    String hintText,
    TextEditingController controller, {
    bool obscureText = false,
    bool isObscured = false,
    VoidCallback? onToggleObscure,
  }) {
    return TextField(
      controller: controller,
      cursorColor: Colors.white,
      obscureText: obscureText ? isObscured : false,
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
                    isObscured
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.white,
                  ),
                  onPressed: onToggleObscure,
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

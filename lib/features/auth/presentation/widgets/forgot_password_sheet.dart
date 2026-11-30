import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../../core/widgets/app_loader.dart';
import '../providers/auth_provider.dart';

class ForgotPasswordSheet extends StatefulWidget {
  const ForgotPasswordSheet({super.key, this.authProvider});

  final AuthProvider? authProvider;

  @override
  State<ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<ForgotPasswordSheet> {
  final _emailResetController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _isOtpSent = false;
  bool _obscureNewPassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailResetController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  AuthProvider get _authProvider =>
      widget.authProvider ?? context.read<AuthProvider>();

  InputDecoration _buildInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Colors.white54),
      prefixIcon: Icon(prefixIcon, color: Colors.white),
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.white, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.gold, width: 2),
      ),
    );
  }

  Widget _buildGradientButton({
    required double height,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      height: height * 0.06,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: const LinearGradient(
          colors: [AppColors.blue, AppColors.gold],
        ),
      ),
      child: TextButton(
        onPressed: _isSubmitting ? null : onPressed,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Future<void> _handleSendOtp() async {
    if (_isSubmitting) return;
    final email = _emailResetController.text.trim();
    if (email.isEmpty) {
      await ToastHelper.error('Please enter your email', long: false);
      return;
    }

    final loader = context.read<LoaderProvider>();
    setState(() => _isSubmitting = true);
    loader.showLoader(context);

    final result = await _authProvider.forgotPassword(email: email);
    loader.hideLoader();
    if (mounted) {
      setState(() => _isSubmitting = false);
    }
    if (!mounted) return;

    await result.fold(
      onFailure: (failure) => ToastHelper.error(failure.message, long: false),
      onSuccess: (message) async {
        await ToastHelper.success(message);
        if (mounted) {
          setState(() => _isOtpSent = true);
        }
      },
    );
  }

  Future<void> _handleResetPassword() async {
    if (_isSubmitting) return;
    final email = _emailResetController.text.trim();
    final otp = _otpController.text.trim();
    final newPassword = _newPasswordController.text;

    if (otp.isEmpty || newPassword.isEmpty) {
      await ToastHelper.error('Please fill all fields', long: false);
      return;
    }

    final loader = context.read<LoaderProvider>();
    setState(() => _isSubmitting = true);
    loader.showLoader(context);

    final result = await _authProvider.resetPassword(
      email: email,
      otp: otp,
      newPassword: newPassword,
    );
    loader.hideLoader();
    if (mounted) {
      setState(() => _isSubmitting = false);
    }
    if (!mounted) return;

    await result.fold(
      onFailure: (failure) => ToastHelper.error(failure.message, long: false),
      onSuccess: (message) async {
        await ToastHelper.success(message);
        if (mounted) {
          Navigator.pop(context);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.06,
            vertical: height * 0.03,
          ),
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: height * 0.02),
              Text(
                _isOtpSent ? 'Reset Password' : 'Forgot Password',
                style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: height * 0.01),
              Text(
                _isOtpSent
                    ? 'Enter the OTP sent to your email and set your new password.'
                    : 'Enter your registered email address to receive a 6-digit OTP code.',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              SizedBox(height: height * 0.03),
              if (!_isOtpSent) ...[
                const Text(
                  'Email',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                SizedBox(height: height * 0.01),
                TextField(
                  controller: _emailResetController,
                  cursorColor: Colors.white,
                  style: const TextStyle(color: Colors.white),
                  decoration: _buildInputDecoration(
                    hintText: 'Email',
                    prefixIcon: Icons.email,
                  ),
                ),
                SizedBox(height: height * 0.03),
                _buildGradientButton(
                  height: height,
                  label: 'Send OTP',
                  onPressed: _handleSendOtp,
                ),
              ] else ...[
                const Text(
                  'OTP Code',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                SizedBox(height: height * 0.01),
                TextField(
                  controller: _otpController,
                  cursorColor: Colors.white,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                  decoration: _buildInputDecoration(
                    hintText: 'Enter 6-digit OTP',
                    prefixIcon: Icons.lock_open,
                  ),
                ),
                SizedBox(height: height * 0.025),
                const Text(
                  'New Password',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                SizedBox(height: height * 0.01),
                TextField(
                  controller: _newPasswordController,
                  cursorColor: Colors.white,
                  obscureText: _obscureNewPassword,
                  style: const TextStyle(color: Colors.white),
                  decoration: _buildInputDecoration(
                    hintText: 'New Password',
                    prefixIcon: Icons.key,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureNewPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureNewPassword = !_obscureNewPassword;
                        });
                      },
                    ),
                  ),
                ),
                SizedBox(height: height * 0.03),
                _buildGradientButton(
                  height: height,
                  label: 'Submit',
                  onPressed: _handleResetPassword,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/outlined_text.dart';
import '../providers/auth_provider.dart';
import '../widgets/glow_circle.dart';

class SignUpDetailsPage extends StatefulWidget {
  const SignUpDetailsPage({super.key, required this.email, required this.pass});

  final String email;
  final String pass;

  @override
  State<SignUpDetailsPage> createState() => _SignUpDetailsPageState();
}

class _SignUpDetailsPageState extends State<SignUpDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _rollController = TextEditingController();
  final _phoneController = TextEditingController();

  String? _selectedYear;
  String? _selectedBranch;
  String? _selectedDomain;

  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final loader = context.read<LoaderProvider>();
    final authProvider = context.read<AuthProvider>();
    loader.showLoader(context);

    final result = await authProvider.signup(
      name: _nameController.text.trim(),
      email: widget.email.trim(),
      domain: _selectedDomain ?? 'None',
      roll: _rollController.text.trim(),
      phone: _phoneController.text.trim(),
      branch: _selectedBranch ?? 'None',
      year: _selectedYear ?? 'None',
      password: widget.pass,
    );

    loader.hideLoader();
    if (!mounted) return;

    await result.fold(
      onFailure:
          (failure) => ToastHelper.error(
            failure.message.isNotEmpty
                ? failure.message
                : 'Signup failed. Please try again.',
          ),
      onSuccess: (message) async {
        await ToastHelper.success(message, long: true);
        if (!mounted) return;
        await Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.login,
          (_) => false,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = MediaQuery.sizeOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            appBar: AppBar(
              toolbarHeight: 0,
              backgroundColor: AppColors.background,
            ),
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
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(height: s.height * 0.04),
                            Center(
                              child: Column(
                                children: [
                                  OutlinedText(
                                    text: 'KIIT ROBOTICS',
                                    fontSize: s.width * 0.11,
                                  ),
                                  OutlinedText(
                                    text: 'SOCIETY',
                                    fontSize: s.width * 0.11,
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
                                      'Complete Your Profile',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: AppColors.gold,
                                        fontSize: 25,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: s.height * 0.03),
                                  const Text(
                                    'Name',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: s.height * 0.01),
                                  _buildTextField(
                                    icon: Icons.person,
                                    hintText: 'Enter your full name',
                                    controller: _nameController,
                                    constraints: constraints,
                                    keyboardType: TextInputType.name,
                                    validator: Validators.validateName,
                                  ),
                                  const Text(
                                    'Roll Number',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: s.height * 0.01),
                                  _buildTextField(
                                    icon: Icons.badge,
                                    hintText: 'Enter your roll number',
                                    controller: _rollController,
                                    constraints: constraints,
                                    keyboardType: TextInputType.number,
                                    validator: Validators.validateRoll,
                                  ),
                                  const Text(
                                    'Phone Number',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: s.height * 0.01),
                                  _buildTextField(
                                    icon: Icons.phone,
                                    hintText: 'Enter your phone number',
                                    controller: _phoneController,
                                    constraints: constraints,
                                    keyboardType: TextInputType.phone,
                                    validator: Validators.validatePhone,
                                  ),
                                  const Text(
                                    'Branch',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: s.height * 0.01),
                                  _buildDropdownField(
                                    dropdownValues: AppConstants.branches,
                                    selectedValue: _selectedBranch,
                                    onChanged:
                                        (v) =>
                                            setState(() => _selectedBranch = v),
                                    hintText: 'e.g. CSE, IT, etc',
                                    validatorMessage: 'Please select a branch',
                                  ),
                                  SizedBox(height: s.height * 0.02),
                                  const Text(
                                    'Year',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: s.height * 0.01),
                                  _buildDropdownField(
                                    dropdownValues: AppConstants.years,
                                    selectedValue: _selectedYear,
                                    onChanged:
                                        (v) =>
                                            setState(() => _selectedYear = v),
                                    hintText: 'e.g. 1st, 2nd, etc',
                                    validatorMessage:
                                        'Please select your year of study',
                                  ),
                                  SizedBox(height: s.height * 0.02),
                                  const Text(
                                    'Domain',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: s.height * 0.01),
                                  _buildDropdownField(
                                    dropdownValues: AppConstants.domains,
                                    selectedValue: _selectedDomain,
                                    onChanged:
                                        (v) =>
                                            setState(() => _selectedDomain = v),
                                    hintText: 'e.g. Ops, Embedded, etc',
                                    validatorMessage: 'Please select a domain',
                                  ),
                                  SizedBox(height: s.height * 0.03),
                                  Container(
                                    margin: EdgeInsets.only(
                                      top: constraints.maxHeight * 0.02,
                                      bottom: constraints.maxHeight * 0.01,
                                    ),
                                    width: double.infinity,
                                    height: s.height * 0.06,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppColors.blue,
                                          AppColors.gold,
                                        ],
                                      ),
                                    ),
                                    child: TextButton(
                                      onPressed: _submitForm,
                                      child: const Text(
                                        'Submit',
                                        style: TextStyle(
                                          fontSize: 20,
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField({
    required IconData icon,
    required String hintText,
    required TextEditingController controller,
    required BoxConstraints constraints,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: constraints.maxHeight * 0.025),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        cursorColor: Colors.white,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.transparent,
          hintText: hintText,
          hintStyle: const TextStyle(
            color: Colors.white54,
            overflow: TextOverflow.ellipsis,
          ),
          prefixIcon: Icon(icon, color: Colors.white),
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
        validator: validator,
      ),
    );
  }

  Widget _buildDropdownField({
    required List<String> dropdownValues,
    required String? selectedValue,
    required ValueChanged<String?> onChanged,
    required String hintText,
    required String validatorMessage,
  }) {
    return DropdownButtonFormField<String>(
      iconEnabledColor: Colors.white,
      hint: Text(hintText, style: const TextStyle(color: Colors.white54)),
      dropdownColor: AppColors.gold,
      style: const TextStyle(color: Colors.white, fontSize: 18),
      initialValue: selectedValue,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white, width: 2),
        ),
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items:
          dropdownValues
              .map(
                (value) => DropdownMenuItem<String>(
                  value: value,
                  child: Center(child: Text(value)),
                ),
              )
              .toList(),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return validatorMessage;
        }
        return null;
      },
    );
  }
}

/// Shared input validation helpers preserving existing business rules.
abstract final class Validators {
  static final RegExp _namePattern = RegExp(r'^[a-zA-Z\s]+$');
  static final RegExp _phonePattern = RegExp(r'^[0-9]{10}$');
  static final RegExp _uppercasePattern = RegExp(r'[A-Z]');
  static final RegExp _lowercasePattern = RegExp(r'[a-z]');
  static final RegExp _digitPattern = RegExp(r'[0-9]');
  static final RegExp _specialCharPattern = RegExp(r'[!@#$%^&*(),.?":{}|<>]');

  static bool isValidUniversityEmail(String email) {
    final trimmed = email.trim();
    if (!trimmed.endsWith('@kiit.ac.in')) return false;
    final localPart = trimmed.substring(
      0,
      trimmed.length - '@kiit.ac.in'.length,
    );
    return localPart.isNotEmpty && !localPart.contains(' ');
  }

  static String? validatePassword(String password) {
    if (password.isEmpty) {
      return 'Password is required';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters long';
    }
    if (!password.contains(_uppercasePattern)) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!password.contains(_lowercasePattern)) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!password.contains(_digitPattern)) {
      return 'Password must contain at least one number';
    }
    if (!password.contains(_specialCharPattern)) {
      return 'Password must contain at least one special character';
    }
    return null;
  }

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your name';
    if (trimmed.length < 2) return 'Name must be at least 2 characters';
    if (!_namePattern.hasMatch(trimmed)) {
      return 'Name can only contain letters and spaces';
    }
    return null;
  }

  static String? validateRoll(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your roll number';
    if (trimmed.length < 6) return 'Please enter a valid roll number';
    return null;
  }

  static String? validatePhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your phone number';
    if (!_phonePattern.hasMatch(trimmed)) {
      return 'Please enter a valid 10-digit phone number';
    }
    return null;
  }

  static bool isValidHttpUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    return uri != null &&
        (uri.isScheme('http') || uri.isScheme('https')) &&
        uri.host.isNotEmpty;
  }

  static String? validateRequired(
    String? value, {
    String message = 'This field is required',
  }) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }
}

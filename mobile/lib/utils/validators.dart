class Validators {
  static String normalizeSpaces(String value) {
    return value.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  static String? validateFullName(String? value) {
    final normalized = normalizeSpaces(value ?? '');
    if (normalized.isEmpty) return 'Required';
    if (!RegExp(r'^[A-Za-z]+(?: [A-Za-z]+)*$').hasMatch(normalized)) {
      return 'Full name can contain only letters and spaces.';
    }
    return null;
  }

  static String? validatePhoneNumber(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'Required';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(trimmed)) {
      return 'Please enter a valid 10-digit phone number.';
    }
    return null;
  }

  static String? validateLoanAmount(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'Required';
    if (!RegExp(r'^[1-9]\d*$').hasMatch(trimmed)) {
      return 'Loan amount must be a positive whole number.';
    }
    return null;
  }

  static String? validateExecutive(String? value) {
    final normalized = normalizeSpaces(value ?? '');
    if (normalized.isEmpty) return 'Required';
    if (!RegExp(r'^[A-Za-z]+(?: [A-Za-z]+)*$').hasMatch(normalized)) {
      return 'Case Handling Executive can contain only letters and spaces.';
    }
    return null;
  }

  static String? validateHod(String? value) {
    final normalized = normalizeSpaces(value ?? '');
    if (normalized.isEmpty) return 'Required';
    if (!RegExp(r'^[A-Za-z]+(?: [A-Za-z]+)*$').hasMatch(normalized)) {
      return 'HOD can contain only letters and spaces.';
    }
    return null;
  }
}
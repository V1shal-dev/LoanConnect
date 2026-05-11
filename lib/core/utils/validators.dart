class Validators {
  // Email Validator
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email address';
    }

    return null;
  }

  // Password Validator
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  }

  // Phone Number Validator (Indian)
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    final phoneRegex = RegExp(r'^[6-9]\d{9}$');

    if (!phoneRegex.hasMatch(value.replaceAll(RegExp(r'\s+'), ''))) {
      return 'Enter a valid 10-digit phone number';
    }

    return null;
  }

  // Name Validator
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }

    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }

    return null;
  }

  // Required Field Validator
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // Number Validator
  static String? validateNumber(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }

    if (double.tryParse(value) == null) {
      return 'Enter a valid number';
    }

    return null;
  }

  // PAN Card Validator
  static String? validatePAN(String? value) {
    if (value == null || value.isEmpty) {
      return 'PAN is required';
    }

    final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');

    if (!panRegex.hasMatch(value.toUpperCase())) {
      return 'Enter a valid PAN (e.g., ABCDE1234F)';
    }

    return null;
  }

  // Aadhar Validator
  static String? validateAadhar(String? value) {
    if (value == null || value.isEmpty) {
      return 'Aadhar is required';
    }

    final aadharRegex = RegExp(r'^\d{12}$');

    if (!aadharRegex.hasMatch(value.replaceAll(RegExp(r'\s+'), ''))) {
      return 'Enter a valid 12-digit Aadhar number';
    }

    return null;
  }

  // Amount Validator
  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Amount is required';
    }

    final amount = double.tryParse(value);
    if (amount == null || amount <= 0) {
      return 'Enter a valid amount';
    }

    return null;
  }

  // Pincode Validator
  static String? validatePincode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Pincode is required';
    }

    final pincodeRegex = RegExp(r'^\d{6}$');

    if (!pincodeRegex.hasMatch(value)) {
      return 'Enter a valid 6-digit pincode';
    }

    return null;
  }
}
class Validators {
  static String? username(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Please enter a username.';
    }
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (!email.contains('@') || !email.contains('.')) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    if ((value ?? '').length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value != password) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static String? price(String? value) {
    final parsedPrice = double.tryParse(value ?? '');
    if (parsedPrice == null || !parsedPrice.isFinite || parsedPrice <= 0) {
      return 'Enter a valid price.';
    }
    return null;
  }

  static String? quantity(String? value) {
    final parsedQuantity = int.tryParse(value ?? '');
    if (parsedQuantity == null || parsedQuantity <= 0) {
      return 'Enter a valid quantity.';
    }
    return null;
  }
}

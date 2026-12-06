import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/validators.dart';

class AuthController extends ChangeNotifier {
  bool _disposed = false;
  bool isLoading = false;
  String? message;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      message = 'Please enter your email and password.';
      notifyListeners();
      return false;
    }

    final emailError = Validators.email(email);
    if (emailError != null) {
      message = emailError;
      notifyListeners();
      return false;
    }

    isLoading = true;
    message = null;
    notifyListeners();

    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return true;
    } on AuthException catch (error) {
      message = error.message;
      return false;
    } catch (_) {
      message = 'Login failed. Please try again.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (fullName.trim().isEmpty ||
        email.trim().isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      message = 'Please fill in all fields.';
      notifyListeners();
      return;
    }

    final emailError = Validators.email(email);
    if (emailError != null) {
      message = emailError;
      notifyListeners();
      return;
    }

    final passwordError = Validators.password(password);
    if (passwordError != null) {
      message = passwordError;
      notifyListeners();
      return;
    }

    final confirmationError =
        Validators.confirmPassword(confirmPassword, password);
    if (confirmationError != null) {
      message = confirmationError;
      notifyListeners();
      return;
    }

    isLoading = true;
    message = null;
    notifyListeners();

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName.trim()},
      );

      message = response.user != null
          ? 'Account created successfully! Check your email if confirmation is required.'
          : 'Registration failed. Please try again.';
    } on AuthException catch (error) {
      message = error.message;
    } catch (_) {
      message = 'Something went wrong. Please try again.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void clearMessage() {
    message = null;
    notifyListeners();
  }
}

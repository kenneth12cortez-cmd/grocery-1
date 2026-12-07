import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../profile/data/profile_repository.dart';
import '../data/auth_repository.dart';
import '../../../core/utils/validators.dart';

enum RegistrationResult {
  authenticated,
  authenticatedProfileSyncFailed,
  confirmationRequired,
  failed,
}

class AuthController extends ChangeNotifier {
  final AuthRepository _repository;
  final ProfileRepository _profileRepository;
  bool _disposed = false;
  bool isLoading = false;
  String? message;

  AuthController({
    AuthRepository? repository,
    ProfileRepository? profileRepository,
  }) : _repository = repository ?? SupabaseAuthRepository(),
       _profileRepository = profileRepository ?? SupabaseProfileRepository();

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<bool> login({required String email, required String password}) async {
    if (email.trim().isEmpty || password.isEmpty) {
      message = 'Please enter your email and password.';
      notifyListeners();
      return false;
    }

    isLoading = true;
    message = null;
    notifyListeners();

    try {
      debugPrint('[Login] calling signInWithPassword');
      await _repository.signIn(email: email.trim(), password: password);
      debugPrint('[Login] signIn success');
      return true;
    } on AuthException catch (error) {
      debugPrint('[Login] signIn error: ${error.message}');
      message = error.message;
      return false;
    } catch (error, stackTrace) {
      debugPrint('[Login] signIn error: $error\n$stackTrace');
      message = 'Login failed. Please try again.';
      return false;
    } finally {
      if (!_disposed) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<RegistrationResult> register({
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final usernameError = Validators.username(username);
    if (usernameError != null) {
      message = usernameError;
      notifyListeners();
      return RegistrationResult.failed;
    }

    if (email.trim().isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      message = 'Please fill in all fields.';
      notifyListeners();
      return RegistrationResult.failed;
    }

    final emailError = Validators.email(email);
    if (emailError != null) {
      message = emailError;
      notifyListeners();
      return RegistrationResult.failed;
    }

    final passwordError = Validators.password(password);
    if (passwordError != null) {
      message = passwordError;
      notifyListeners();
      return RegistrationResult.failed;
    }

    final confirmationError = Validators.confirmPassword(
      confirmPassword,
      password,
    );
    if (confirmationError != null) {
      message = confirmationError;
      notifyListeners();
      return RegistrationResult.failed;
    }

    isLoading = true;
    message = null;
    notifyListeners();

    try {
      final response = await _repository.signUp(
        email: email.trim(),
        password: password,
        username: username.trim(),
      );

      if (response.userId == null) {
        message = 'Registration failed. Please try again.';
        return RegistrationResult.failed;
      }

      if (!response.hasSession) {
        message = 'Account created. Verify your email before logging in.';
        return RegistrationResult.confirmationRequired;
      }

      try {
        await _profileRepository.ensureProfile(
          userId: response.userId!,
          username: username.trim(),
        );
      } on PostgrestException catch (error) {
        message =
            'Account created, but profile could not be saved: '
            '${error.message}';
        return RegistrationResult.authenticatedProfileSyncFailed;
      } catch (_) {
        message = 'Account created, but profile could not be saved.';
        return RegistrationResult.authenticatedProfileSyncFailed;
      }
      message = 'Account created successfully!';
      return RegistrationResult.authenticated;
    } on AuthException catch (error) {
      message = error.message;
      return RegistrationResult.failed;
    } catch (_) {
      message = 'Could not complete registration. Please try again.';
      return RegistrationResult.failed;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> requestPasswordReset(String email) async {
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
      await _repository.resetPasswordForEmail(email.trim());
      message = 'If an account exists for this email, a password reset link has been sent.';
      return true;
    } on AuthException catch (error) {
      message = error.message;
      return false;
    } catch (_) {
      message = 'Could not send a password reset email. Please try again.';
      return false;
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

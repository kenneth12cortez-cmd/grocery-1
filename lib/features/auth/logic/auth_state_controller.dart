import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/validators.dart';
import '../data/auth_repository.dart';

class AuthStateController extends ChangeNotifier {
  final AuthRepository _repository;
  late final StreamSubscription<AuthState> _subscription;
  bool _disposed = false;

  AuthStateController({AuthRepository? repository})
    : _repository = repository ?? SupabaseAuthRepository() {
    isAuthenticated = _repository.isAuthenticated;
    _subscription = _repository.authStateChanges.listen(
      (state) {
        isAuthenticated = state.session != null;
        if (state.event == AuthChangeEvent.passwordRecovery) {
          isPasswordRecoveryPending = true;
        }
        notifyListeners();
      },
      onError: (Object error) {
        message = 'Could not receive authentication updates: $error';
        notifyListeners();
      },
    );
  }

  bool isAuthenticated = false;
  bool isPasswordRecoveryPending = false;
  bool isSavingPassword = false;
  String? message;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  Future<bool> updatePassword({
    required String password,
    required String confirmPassword,
  }) async {
    final passwordError = Validators.password(password);
    if (passwordError != null) {
      message = passwordError;
      notifyListeners();
      return false;
    }
    final confirmationError = Validators.confirmPassword(
      confirmPassword,
      password,
    );
    if (confirmationError != null) {
      message = confirmationError;
      notifyListeners();
      return false;
    }

    isSavingPassword = true;
    message = null;
    notifyListeners();
    try {
      await _repository.updatePassword(password);
      isPasswordRecoveryPending = false;
      message = null;
      return true;
    } on AuthException catch (error) {
      message = error.message;
      return false;
    } catch (_) {
      message = 'Could not update your password. Please try again.';
      return false;
    } finally {
      isSavingPassword = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

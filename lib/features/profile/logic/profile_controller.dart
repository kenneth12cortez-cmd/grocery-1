import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/validators.dart';
import '../../auth/data/auth_repository.dart';
import '../../dashboard/data/dashboard_repository.dart';
import '../data/profile_repository.dart';

class ProfileController extends ChangeNotifier {
  final ProfileRepository _repository;
  final DashboardDataRepository _dashboardRepository;
  final AuthRepository _authRepository;
  bool _disposed = false;

  ProfileController({
    ProfileRepository? repository,
    DashboardDataRepository? dashboardRepository,
    AuthRepository? authRepository,
  }) : _repository = repository ?? SupabaseProfileRepository(),
       _dashboardRepository = dashboardRepository ?? DashboardRepository(),
       _authRepository = authRepository ?? SupabaseAuthRepository() {
    username = _repository.username;
  }

  late String username;
  DashboardData? activityData;
  bool isSaving = false;
  bool isUpdatingPassword = false;
  bool isLoggingOut = false;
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

  String get initial => username.isEmpty ? 'U' : username[0].toUpperCase();
  String get email => _repository.email;

  Future<void> loadProfile() async {
    message = null;
    await Future.wait([_loadUsername(), _loadActivity()]);
    notifyListeners();
  }

  Future<void> _loadUsername() async {
    try {
      username = await _repository.fetchUsername();
    } on PostgrestException catch (error) {
      message = 'Could not load profile: ${error.message}';
    } catch (error) {
      message = 'Could not load profile: $error';
    }
  }

  Future<void> _loadActivity() async {
    try {
      activityData = await _dashboardRepository.fetchDashboardData();
    } catch (error) {
      message = 'Could not load activity counts: $error';
    }
  }

  Future<bool> updateProfile({required String newUsername}) async {
    final usernameError = Validators.username(newUsername);
    if (usernameError != null) {
      message = usernameError;
      notifyListeners();
      return false;
    }

    isSaving = true;
    message = null;
    notifyListeners();

    try {
      await _repository.updateProfile(username: newUsername.trim());
      username = newUsername.trim();
      message = 'Profile updated successfully!';
      return true;
    } on AuthException catch (error) {
      message = error.message;
      return false;
    } on PostgrestException catch (error) {
      message = 'Could not update profile: ${error.message}';
      return false;
    } catch (error) {
      message = 'Could not update profile: $error';
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updatePassword({
    required String newPassword,
    required String confirmPassword,
  }) async {
    final passwordError = Validators.password(newPassword);
    if (passwordError != null) {
      message = passwordError;
      notifyListeners();
      return false;
    }
    final confirmationError = Validators.confirmPassword(
      confirmPassword,
      newPassword,
    );
    if (confirmationError != null) {
      message = confirmationError;
      notifyListeners();
      return false;
    }

    if (isUpdatingPassword) return false;
    isUpdatingPassword = true;
    message = null;
    notifyListeners();
    try {
      await _authRepository.updatePassword(newPassword);
      message = 'Password updated successfully.';
      return true;
    } on AuthException catch (error) {
      message = error.message;
      return false;
    } catch (error) {
      message = 'Could not update password: $error';
      return false;
    } finally {
      isUpdatingPassword = false;
      notifyListeners();
    }
  }

  Future<bool> logout() async {
    if (isLoggingOut) return false;
    isLoggingOut = true;
    message = null;
    notifyListeners();
    try {
      await _repository.signOut();
      return true;
    } on AuthException catch (error) {
      message = error.message;
    } catch (error) {
      message = 'Could not log out: $error';
    } finally {
      isLoggingOut = false;
      notifyListeners();
    }
    return false;
  }

  void clearMessage() {
    message = null;
    notifyListeners();
  }
}

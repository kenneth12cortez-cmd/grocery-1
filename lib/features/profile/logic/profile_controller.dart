import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/profile_repository.dart';

class ProfileController extends ChangeNotifier {
  final ProfileRepository _repository;
  bool _disposed = false;

  ProfileController({ProfileRepository? repository})
    : _repository = repository ?? SupabaseProfileRepository() {
    username = _repository.username;
    bio = _repository.bio;
  }

  late String username;
  late String bio;
  bool isSaving = false;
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

  String get initial => username[0].toUpperCase();
  String get email => _repository.email;

  Future<void> loadProfile() async {
    try {
      username = await _repository.fetchUsername();
      notifyListeners();
    } on PostgrestException catch (error) {
      message = 'Could not load profile: ${error.message}';
      notifyListeners();
    } catch (_) {
      message = 'Could not load profile.';
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String newUsername,
    required String newBio,
  }) async {
    isSaving = true;
    message = null;
    notifyListeners();

    try {
      await _repository.updateProfile(
        username: newUsername.trim(),
        bio: newBio.trim(),
      );
      username = newUsername.trim();
      bio = newBio.trim();
      message = 'Profile updated successfully!';
      return true;
    } on AuthException catch (error) {
      message = error.message;
      return false;
    } on PostgrestException catch (error) {
      message = 'Could not update profile: ${error.message}';
      return false;
    } catch (_) {
      message = 'Could not update profile.';
      return false;
    } finally {
      isSaving = false;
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

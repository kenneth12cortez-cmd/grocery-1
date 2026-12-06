import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileController extends ChangeNotifier {
  final SupabaseClient _client;
  bool _disposed = false;

  ProfileController({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client {
    bio = _client.auth.currentUser?.userMetadata?['bio']?.toString() ?? '';
  }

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

  String get username {
    final fullName = _client.auth.currentUser?.userMetadata?['full_name']
        ?.toString()
        .trim();
    return fullName == null || fullName.isEmpty ? 'User' : fullName;
  }

  String get initial => username[0].toUpperCase();
  String get email => _client.auth.currentUser?.email ?? '';

  Future<bool> updateBio(String newBio) async {
    isSaving = true;
    message = null;
    notifyListeners();

    try {
      await _client.auth.updateUser(UserAttributes(data: {'bio': newBio}));
      bio = newBio;
      message = 'Profile updated successfully!';
      return true;
    } on AuthException catch (error) {
      message = error.message;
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
      await _client.auth.signOut();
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

import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRegistration {
  final String? userId;
  final bool hasSession;

  const AuthRegistration({required this.userId, required this.hasSession});

  factory AuthRegistration.fromResponse(AuthResponse response) {
    return AuthRegistration(
      userId: response.user?.id,
      hasSession: response.session != null,
    );
  }
}

abstract class AuthRepository {
  User? get currentUser;
  bool get isAuthenticated;
  Stream<AuthState> get authStateChanges;

  Future<void> signIn({required String email, required String password});

  Future<AuthRegistration> signUp({
    required String email,
    required String password,
    required String username,
  });

  Future<void> resetPasswordForEmail(String email);
  Future<void> updatePassword(String password);
}

class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient _client;

  SupabaseAuthRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  @override
  User? get currentUser => _client.auth.currentUser;

  @override
  bool get isAuthenticated => currentUser != null;

  @override
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<AuthRegistration> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'username': username},
    );
    return AuthRegistration.fromResponse(response);
  }

  @override
  Future<void> resetPasswordForEmail(String email) {
    return _client.auth.resetPasswordForEmail(email);
  }

  @override
  Future<void> updatePassword(String password) async {
    await _client.auth.updateUser(UserAttributes(password: password));
  }
}

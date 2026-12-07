import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/logic/auth_controller.dart';
import 'package:flutter_application_1/features/profile/data/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'registration with a session creates a profile and authenticates',
    () async {
      final authRepository = _FakeAuthRepository(
        registration: const AuthRegistration(
          userId: 'user-id',
          hasSession: true,
        ),
      );
      final profileRepository = _FakeProfileRepository();
      final controller = AuthController(
        repository: authRepository,
        profileRepository: profileRepository,
      );
      addTearDown(controller.dispose);

      final result = await controller.register(
        username: 'FreshShopper',
        email: 'shopper@example.com',
        password: 'secret1',
        confirmPassword: 'secret1',
      );

      expect(result, RegistrationResult.authenticated);
      expect(profileRepository.profileUserId, 'user-id');
      expect(profileRepository.profileUsername, 'FreshShopper');
    },
  );

  test('registration without a session requires email confirmation', () async {
    final profileRepository = _FakeProfileRepository();
    final controller = AuthController(
      repository: _FakeAuthRepository(
        registration: const AuthRegistration(
          userId: 'user-id',
          hasSession: false,
        ),
      ),
      profileRepository: profileRepository,
    );
    addTearDown(controller.dispose);

    final result = await controller.register(
      username: 'FreshShopper',
      email: 'shopper@example.com',
      password: 'secret1',
      confirmPassword: 'secret1',
    );

    expect(result, RegistrationResult.confirmationRequired);
    expect(controller.message, contains('Verify your email'));
    expect(profileRepository.profileUserId, isNull);
  });

  test('password reset is delegated to the auth repository', () async {
    final authRepository = _FakeAuthRepository();
    final controller = AuthController(
      repository: authRepository,
      profileRepository: _FakeProfileRepository(),
    );
    addTearDown(controller.dispose);

    expect(
      await controller.requestPasswordReset('shopper@example.com'),
      isTrue,
    );
    expect(authRepository.resetEmail, 'shopper@example.com');
    expect(controller.message, contains('password reset link'));
  });
}

class _FakeAuthRepository implements AuthRepository {
  final AuthRegistration registration;
  String? resetEmail;

  _FakeAuthRepository({
    this.registration = const AuthRegistration(
      userId: 'user-id',
      hasSession: true,
    ),
  });

  @override
  bool get isAuthenticated => false;

  @override
  User? get currentUser => null;

  @override
  Stream<AuthState> get authStateChanges => const Stream.empty();

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<AuthRegistration> signUp({
    required String email,
    required String password,
    required String username,
  }) async => registration;

  @override
  Future<void> resetPasswordForEmail(String email) async {
    resetEmail = email;
  }

  @override
  Future<void> updatePassword(String password) async {}
}

class _FakeProfileRepository implements ProfileRepository {
  String? profileUserId;
  String? profileUsername;

  @override
  String get username => 'User';

  @override
  String get bio => '';

  @override
  String get email => '';

  @override
  Future<void> ensureProfile({
    required String userId,
    required String username,
  }) async {
    profileUserId = userId;
    profileUsername = username;
  }

  @override
  Future<String> fetchUsername() async => username;

  @override
  Future<void> updateProfile({
    required String username,
    required String bio,
  }) async {}

  @override
  Future<void> signOut() async {}
}

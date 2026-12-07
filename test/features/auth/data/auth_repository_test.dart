import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  const user = User(
    id: 'auth-user-id',
    appMetadata: {},
    userMetadata: null,
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  );

  test('registration response retains user ID and missing session', () {
    final registration = AuthRegistration.fromResponse(
      AuthResponse(user: user),
    );

    expect(registration.userId, 'auth-user-id');
    expect(registration.hasSession, isFalse);
  });

  test('registration response detects an authenticated session', () {
    final registration = AuthRegistration.fromResponse(
      AuthResponse(
        session: Session(
          accessToken: 'access-token',
          tokenType: 'bearer',
          user: user,
        ),
      ),
    );

    expect(registration.userId, 'auth-user-id');
    expect(registration.hasSession, isTrue);
  });
}

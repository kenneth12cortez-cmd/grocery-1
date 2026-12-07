import 'dart:async';

import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/presentation/pages/auth_gate.dart';
import 'package:flutter_application_1/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_application_1/features/dashboard/data/dashboard_repository.dart';
import 'package:flutter_application_1/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter_application_1/features/profile/data/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  testWidgets('login validates and displays field errors before sign-in', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          authRepository: repository,
          profileRepository: _FakeProfileRepository(),
        ),
      ),
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Please enter your email.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
    expect(repository.signInCalls, 0);
    await tester.pumpWidget(const SizedBox());
    await repository.dispose();
  });

  testWidgets('login displays auth errors and re-enables its button', (
    tester,
  ) async {
    final repository = _FakeAuthRepository()
      ..signInError = const AuthException('Invalid credentials');
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          authRepository: repository,
          profileRepository: _FakeProfileRepository(),
        ),
      ),
    );
    await _enterCredentials(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repository.signInCalls, 1);
    expect(find.text('Invalid credentials'), findsOneWidget);
    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Login'),
    );
    expect(button.onPressed, isNotNull);
    await tester.pumpWidget(const SizedBox());
    await repository.dispose();
  });

  testWidgets('login displays unexpected sign-in failures', (tester) async {
    final repository = _FakeAuthRepository()
      ..signInError = StateError('network unavailable');
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          authRepository: repository,
          profileRepository: _FakeProfileRepository(),
        ),
      ),
    );
    await _enterCredentials(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Login failed. Please try again.'), findsOneWidget);
    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Login'),
    );
    expect(button.onPressed, isNotNull);
    await tester.pumpWidget(const SizedBox());
    await repository.dispose();
  });

  testWidgets('successful sign-in lets AuthGate show the dashboard', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: AuthGate(
          authRepository: repository,
          profileRepository: _FakeProfileRepository(),
          dashboardBuilder: (_) => const Text('Dashboard'),
        ),
      ),
    );
    await _enterCredentials(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    await tester.pump();

    expect(repository.signInCalls, 1);
    expect(repository.lastEmail, 'legacy-account');
    expect(repository.lastPassword, 'secret1');
    expect(find.text('Dashboard'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await repository.dispose();
  });

  testWidgets('sign-out returns to AuthGate and login works again', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    final profileRepository = _FakeProfileRepository(
      onSignOut: repository.signOut,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: AuthGate(
          authRepository: repository,
          profileRepository: profileRepository,
          dashboardBuilder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ProfilePage(
                      profileRepository: profileRepository,
                      dashboardRepository: _UnusedDashboardRepository(),
                      authRepository: repository,
                    ),
                  ),
                );
              },
              child: const Text('Open Profile'),
            ),
          ),
        ),
      ),
    );
    await _enterCredentials(tester);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Open Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log Out'));
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Log Out'));
    await tester.pumpAndSettle();

    expect(find.text('Open Profile'), findsNothing);
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    await _enterCredentials(tester);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    await tester.pump();

    expect(repository.signInCalls, 2);
    expect(find.text('Open Profile'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await repository.dispose();
  });
}

class _UnusedDashboardRepository implements DashboardDataRepository {
  @override
  Future<DashboardData> fetchDashboardData() async => const DashboardData(
    productCount: 0,
    storeCount: 0,
    priceLogCount: 0,
    shrinkflationProducts: [],
    topSavings: [],
    recentEntries: [],
  );
}

Future<void> _enterCredentials(WidgetTester tester) async {
  final email = find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.hintText == 'Email',
  );
  final password = find.byWidgetPredicate(
    (widget) =>
        widget is TextField && widget.decoration?.hintText == 'Password',
  );
  await tester.enterText(email, 'legacy-account');
  await tester.enterText(password, 'secret1');
}

class _FakeAuthRepository implements AuthRepository {
  final StreamController<AuthState> _authEvents =
      StreamController<AuthState>.broadcast(sync: true);
  Object? signInError;
  int signInCalls = 0;
  String? lastEmail;
  String? lastPassword;
  bool _isAuthenticated = false;
  User? _currentUser;

  @override
  bool get isAuthenticated => _isAuthenticated;

  @override
  User? get currentUser => _currentUser;

  @override
  Stream<AuthState> get authStateChanges => _authEvents.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    signInCalls++;
    lastEmail = email;
    lastPassword = password;
    final error = signInError;
    if (error != null) throw error;

    const user = User(
      id: 'user-id',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      email: 'shopper@example.com',
      createdAt: '2026-01-01T00:00:00Z',
    );
    _currentUser = user;
    _isAuthenticated = true;
    _authEvents.add(
      AuthState(
        AuthChangeEvent.signedIn,
        Session(accessToken: 'access-token', tokenType: 'bearer', user: user),
      ),
    );
  }

  @override
  Future<AuthRegistration> signUp({
    required String email,
    required String password,
    required String username,
  }) async => const AuthRegistration(userId: null, hasSession: false);

  @override
  Future<void> resetPasswordForEmail(String email) async {}

  @override
  Future<void> updatePassword(String password) async {}

  Future<void> signOut() async {
    _currentUser = null;
    _isAuthenticated = false;
    _authEvents.add(const AuthState(AuthChangeEvent.signedOut, null));
  }

  Future<void> dispose() => _authEvents.close();
}

class _FakeProfileRepository implements ProfileRepository {
  final Future<void> Function()? onSignOut;

  _FakeProfileRepository({this.onSignOut});

  @override
  String get username => 'User';

  @override
  String get email => 'shopper@example.com';

  @override
  Future<void> ensureProfile({
    required String userId,
    required String username,
  }) async {}

  @override
  Future<String> fetchUsername() async => username;

  @override
  Future<void> updateProfile({required String username}) async {}

  @override
  Future<void> signOut() async {
    await onSignOut?.call();
  }
}

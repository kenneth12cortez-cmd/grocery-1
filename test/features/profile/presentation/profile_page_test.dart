import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/dashboard/data/dashboard_repository.dart';
import 'package:flutter_application_1/features/profile/data/profile_repository.dart';
import 'package:flutter_application_1/features/profile/logic/profile_controller.dart';
import 'package:flutter_application_1/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../compact_viewport.dart';

void main() {
  testWidgets('shows identity, activity counts, and account standards', (
    tester,
  ) async {
    useCompactViewport(tester);
    await tester.pumpWidget(_profileApp());
    await tester.pumpAndSettle();

    expect(find.text('Fresh Shopper'), findsOneWidget);
    expect(find.text('shopper@example.com'), findsOneWidget);
    expect(find.text('Products'), findsOneWidget);
    expect(find.text('Stores'), findsOneWidget);
    expect(find.text('Price Entries'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(
      find.text('Currency: PHP (₱)\nStandard Units: 100g / 100ml / 1 pc'),
      findsOneWidget,
    );
    expect(find.text('BIO'), findsNothing);
    expect(find.text('My Grocery lists'), findsNothing);
    expect(find.text('Log Out'), findsOneWidget);
  });

  testWidgets('updates the username from the edit sheet', (tester) async {
    useCompactViewport(tester);
    final profileRepository = _FakeProfileRepository();
    await tester.pumpWidget(_profileApp(profileRepository: profileRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit username'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Username'), findsNWidgets(2));
    expect(find.text('Fresh Shopper'), findsNWidgets(2));

    await tester.enterText(find.byType(TextFormField), 'New Shopper');
    await tester.tap(find.text('Save Username'));
    await tester.pumpAndSettle();

    expect(profileRepository.savedUsername, 'New Shopper');
    expect(find.text('New Shopper'), findsOneWidget);
    expect(find.text('Profile updated successfully!'), findsOneWidget);
  });

  test('validates new passwords before calling the auth repository', () async {
    final authRepository = _FakeAuthRepository();
    final controller = ProfileController(
      repository: _FakeProfileRepository(),
      dashboardRepository: _FakeDashboardRepository(),
      authRepository: authRepository,
    );
    addTearDown(controller.dispose);

    expect(
      await controller.updatePassword(
        newPassword: 'short',
        confirmPassword: 'short',
      ),
      isFalse,
    );
    expect(controller.message, 'Password must be at least 6 characters.');
    expect(authRepository.updatedPassword, isNull);

    expect(
      await controller.updatePassword(
        newPassword: 'valid-pass',
        confirmPassword: 'different-pass',
      ),
      isFalse,
    );
    expect(controller.message, 'Passwords do not match.');
    expect(authRepository.updatedPassword, isNull);

    expect(
      await controller.updatePassword(
        newPassword: 'valid-pass',
        confirmPassword: 'valid-pass',
      ),
      isTrue,
    );
    expect(authRepository.updatedPassword, 'valid-pass');
    expect(controller.message, 'Password updated successfully.');
  });
}

Widget _profileApp({ProfileRepository? profileRepository}) {
  return MaterialApp(
    home: ProfilePage(
      profileRepository: profileRepository ?? _FakeProfileRepository(),
      dashboardRepository: _FakeDashboardRepository(),
      authRepository: _FakeAuthRepository(),
    ),
  );
}

class _FakeProfileRepository implements ProfileRepository {
  String currentUsername = 'Fresh Shopper';
  String? savedUsername;

  @override
  String get username => currentUsername;

  @override
  String get email => 'shopper@example.com';

  @override
  Future<void> ensureProfile({
    required String userId,
    required String username,
  }) async {}

  @override
  Future<String> fetchUsername() async => currentUsername;

  @override
  Future<void> updateProfile({required String username}) async {
    savedUsername = username;
    currentUsername = username;
  }

  @override
  Future<void> signOut() async {}
}

class _FakeDashboardRepository implements DashboardDataRepository {
  @override
  Future<DashboardData> fetchDashboardData() async => const DashboardData(
    productCount: 3,
    storeCount: 2,
    priceLogCount: 8,
    shrinkflationProducts: [],
    topSavings: [],
    recentEntries: [],
  );
}

class _FakeAuthRepository implements AuthRepository {
  String? updatedPassword;

  @override
  User? get currentUser => null;

  @override
  bool get isAuthenticated => true;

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
  }) async => const AuthRegistration(userId: null, hasSession: false);

  @override
  Future<void> resetPasswordForEmail(String email) async {}

  @override
  Future<void> updatePassword(String password) async {
    updatedPassword = password;
  }
}

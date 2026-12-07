import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_application_1/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_application_1/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'http://localhost:54321',
      publishableKey: 'test-key',
    );
  });

  testWidgets('Freshly app starts successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const FreshlyApp());
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Freshly'), findsNothing);
  });

  testWidgets('login password visibility can be toggled', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    final passwordField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.hintText == 'Password',
    );

    expect(tester.widget<TextField>(passwordField).obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(tester.widget<TextField>(passwordField).obscureText, isFalse);
  });

  testWidgets('forgot password dialog uses the typed login email', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    final emailField = find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.hintText == 'Email',
    );
    await tester.enterText(emailField, 'shopper@example.com');
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    final resetEmailField = tester
        .widgetList<TextFormField>(find.byType(TextFormField))
        .last;
    expect(resetEmailField.controller?.text, 'shopper@example.com');
  });
}

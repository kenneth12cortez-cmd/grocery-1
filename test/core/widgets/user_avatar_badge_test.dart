import 'package:flutter_application_1/core/widgets/user_avatar_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('uses a safe fallback for an empty username', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: UserAvatarBadge(username: '  ', size: 36)),
      ),
    );

    expect(find.text('U'), findsOneWidget);
    expect(tester.widget<CircleAvatar>(find.byType(CircleAvatar)).radius, 18);
  });

  testWidgets('uses the uppercase first character of the username', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: UserAvatarBadge(username: ' shopper', size: 48)),
      ),
    );

    expect(find.text('S'), findsOneWidget);
  });
}

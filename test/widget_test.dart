
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('Freshly app starts successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const FreshlyApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Freshly'), findsNothing);
  });
}

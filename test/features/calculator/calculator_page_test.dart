import 'package:flutter_application_1/features/calculator/presentation/pages/calculator_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../compact_viewport.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'calculates explicitly, records comparisons, and marks edits stale',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: CalculatorPage()));
      await tester.pumpAndSettle();

      expect(find.text('Enter details & tap Calculate'), findsOneWidget);
      final saveButton = find.widgetWithText(
        ElevatedButton,
        'Save as Price Entry',
      );
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Save as Price Entry'),
        200,
        scrollable: scrollable,
      );
      expect(tester.widget<ElevatedButton>(saveButton).onPressed, isNull);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('calculator-price-0')),
        -200,
        scrollable: scrollable,
      );
      await tester.enterText(
        find.byKey(const ValueKey('calculator-price-0')),
        '50',
      );
      await tester.enterText(
        find.byKey(const ValueKey('calculator-count-0')),
        '2',
      );
      await tester.enterText(
        find.byKey(const ValueKey('calculator-size-0')),
        '100',
      );
      final calculateButton = find.widgetWithText(ElevatedButton, 'Calculate');
      await tester.scrollUntilVisible(
        calculateButton,
        -200,
        scrollable: scrollable,
      );
      await tester.tap(calculateButton);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('₱25.00 / 100g').first);
      expect(find.text('₱25.00 / 100g'), findsNWidgets(2));
      expect(find.textContaining('₱50.00 ÷ (2 × 100g = 200g)'), findsOneWidget);
      expect(find.textContaining('₱25.00 / pc • 100g / pc'), findsNWidgets(2));
      await tester.scrollUntilVisible(
        find.text('Save as Price Entry'),
        200,
        scrollable: scrollable,
      );
      expect(tester.widget<ElevatedButton>(saveButton).onPressed, isNotNull);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('calculator-price-0')),
        -200,
        scrollable: scrollable,
      );
      await tester.enterText(
        find.byKey(const ValueKey('calculator-price-0')),
        '40',
      );
      await tester.scrollUntilVisible(
        calculateButton,
        -200,
        scrollable: scrollable,
      );
      await tester.tap(calculateButton);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('BEST VALUE'),
        250,
        scrollable: scrollable,
      );
      expect(find.text('BEST VALUE'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Save as Price Entry'),
        -200,
        scrollable: scrollable,
      );
      expect(tester.widget<ElevatedButton>(saveButton).onPressed, isNotNull);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('calculator-price-0')),
        -200,
        scrollable: scrollable,
      );
      await tester.enterText(
        find.byKey(const ValueKey('calculator-price-0')),
        '0',
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Save as Price Entry'),
        200,
        scrollable: scrollable,
      );
      expect(tester.widget<ElevatedButton>(saveButton).onPressed, isNull);
    },
  );

  testWidgets('calculator rows fit a compact viewport', (tester) async {
    useCompactViewport(tester);
    await tester.pumpWidget(const MaterialApp(home: CalculatorPage()));
    await tester.pumpAndSettle();

    final modeSelector = find.byType(DropdownButtonFormField<bool>);
    await tester.tap(modeSelector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Whole pack total'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<DropdownButtonFormField<bool>>(modeSelector).initialValue,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('whole-pack mode keeps the count editable', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CalculatorPage()));
    await tester.pumpAndSettle();

    final initialCountFinder = find.byKey(const ValueKey('calculator-count-0'));
    await tester.enterText(initialCountFinder, '70');
    await tester.tap(find.text('Whole pack total'));
    await tester.pumpAndSettle();

    final countFieldFinder = find.byKey(const ValueKey('calculator-count-1'));
    final countField = tester.widget<TextFormField>(countFieldFinder);
    expect(countField.enabled, isTrue);
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: countFieldFinder,
              matching: find.byType(TextField),
            ),
          )
          .controller
          ?.text,
      '70',
    );

    await tester.tap(find.text('Per item'));
    await tester.pumpAndSettle();

    final unlockedCountFinder = find.byKey(
      const ValueKey('calculator-count-2'),
    );
    final unlockedCountField = tester.widget<TextFormField>(
      unlockedCountFinder,
    );
    expect(unlockedCountField.enabled, isTrue);
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: unlockedCountFinder,
              matching: find.byType(TextField),
            ),
          )
          .controller
          ?.text,
      '70',
    );
  });
}

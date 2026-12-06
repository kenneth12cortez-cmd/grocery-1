import 'package:flutter_application_1/features/stores/presentation/widgets/add_store_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('validates the name and returns its trimmed value', (
    tester,
  ) async {
    StoreFormValues? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                submitted = await showDialog<StoreFormValues>(
                  context: context,
                  builder: (context) => const AddStoreDialog(),
                );
              },
              child: const Text('Open Add Store'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Add Store'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Store name cannot be empty.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '  Market  ');
    await tester.enterText(fields.at(1), ' Downtown ');
    await tester.enterText(fields.at(2), ' Main Street ');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(submitted?.name, 'Market');
    expect(submitted?.branch, 'Downtown');
    expect(submitted?.location, 'Main Street');
  });
}

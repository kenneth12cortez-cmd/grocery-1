import 'package:flutter_application_1/features/products/presentation/widgets/edit_product_dialog.dart';
import 'package:flutter_application_1/features/stores/data/models/product_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('returns the selected emoji when editing a product', (
    tester,
  ) async {
    ProductFormValues? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                submitted = await showDialog<ProductFormValues>(
                  context: context,
                  builder: (context) => EditProductDialog(
                    product: Product(
                      id: 1,
                      name: 'Apples',
                      brand: null,
                      categoryId: null,
                      ownerId: 'owner',
                      createdAt: DateTime(2026),
                    ),
                    categories: const [],
                  ),
                );
              },
              child: const Text('Open Edit Product'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Edit Product'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change icon'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('🍎'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(submitted?.emoji, '🍎');
  });
}

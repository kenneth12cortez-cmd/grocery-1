import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/emoji_picker_field.dart';
import '../../../stores/data/models/product_model.dart';

class ProductFormValues {
  final String name;
  final String? brand;
  final int? categoryId;
  final String? emoji;

  const ProductFormValues({
    required this.name,
    required this.brand,
    required this.categoryId,
    required this.emoji,
  });
}

class EditProductDialog extends StatefulWidget {
  final Product product;
  final List<ProductCategory> categories;

  const EditProductDialog({
    super.key,
    required this.product,
    required this.categories,
  });

  @override
  State<EditProductDialog> createState() => _EditProductDialogState();
}

class _EditProductDialogState extends State<EditProductDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _brandController;
  int? _selectedCategoryId;
  String? _selectedEmoji;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.name);
    _brandController = TextEditingController(text: widget.product.brand ?? '');
    _selectedEmoji = widget.product.emoji;
    _selectedCategoryId =
        widget.categories.any(
          (category) => category.id == widget.product.categoryId,
        )
        ? widget.product.categoryId
        : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    String? optionalValue(String value) =>
        value.trim().isEmpty ? null : value.trim();
    Navigator.of(context).pop(
      ProductFormValues(
        name: _nameController.text.trim(),
        brand: optionalValue(_brandController.text),
        categoryId: _selectedCategoryId,
        emoji: _selectedEmoji,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit Product'),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EmojiPickerField(
              value: _selectedEmoji,
              defaultEmoji: '🛒',
              kind: EmojiPickerKind.product,
              onChanged: (value) => setState(() => _selectedEmoji = value),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              autofocus: false,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Product name cannot be empty.'
                  : null,
              decoration: const InputDecoration(
                labelText: 'Product Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _brandController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Brand (optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              isExpanded: true,
              initialValue: _selectedCategoryId,
              hint: const Text('Uncategorized'),
              decoration: const InputDecoration(
                labelText: 'Product category',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide.none,
                ),
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Uncategorized'),
                ),
                ...widget.categories.map(
                  (category) => DropdownMenuItem<int?>(
                    value: category.id,
                    child: Text(category.name),
                  ),
                ),
              ],
              onChanged: (value) => setState(() => _selectedCategoryId = value),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      ElevatedButton(onPressed: _submit, child: const Text('Save')),
    ],
  );
}

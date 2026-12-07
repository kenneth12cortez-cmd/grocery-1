import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/emoji_picker_field.dart';
import '../../data/models/store_model.dart';

class StoreFormValues {
  final String name;
  final String? emoji;

  const StoreFormValues({required this.name, required this.emoji});
}

class AddStoreDialog extends StatefulWidget {
  final Store? initialStore;

  const AddStoreDialog({super.key, this.initialStore});

  @override
  State<AddStoreDialog> createState() => _AddStoreDialogState();
}

class _AddStoreDialogState extends State<AddStoreDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  String? _selectedEmoji;

  @override
  void initState() {
    super.initState();
    final store = widget.initialStore;
    _nameController = TextEditingController(text: store?.name ?? '');
    _selectedEmoji = store?.emoji;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      StoreFormValues(name: _nameController.text.trim(), emoji: _selectedEmoji),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialStore != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit Store' : 'Add Store'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EmojiPickerField(
                value: _selectedEmoji,
                defaultEmoji: '🏪',
                kind: EmojiPickerKind.store,
                onChanged: (value) => setState(() => _selectedEmoji = value),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                autofocus: false,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Store name cannot be empty.'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Store Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                    borderSide: BorderSide.none,
                  ),
                ),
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
        ElevatedButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}

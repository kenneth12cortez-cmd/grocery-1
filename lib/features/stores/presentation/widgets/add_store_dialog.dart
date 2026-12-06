import 'package:material_ui/material_ui.dart';

import '../../data/models/store_model.dart';

class StoreFormValues {
  final String name;

  const StoreFormValues({required this.name});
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

  @override
  void initState() {
    super.initState();
    final store = widget.initialStore;
    _nameController = TextEditingController(text: store?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context)
        .pop(StoreFormValues(name: _nameController.text.trim()));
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
                  border: OutlineInputBorder(),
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

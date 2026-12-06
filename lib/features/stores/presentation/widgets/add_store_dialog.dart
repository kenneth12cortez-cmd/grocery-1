import 'package:material_ui/material_ui.dart';

import '../../data/models/store_model.dart';

class StoreFormValues {
  final String name;
  final String? branch;
  final String? location;

  const StoreFormValues({
    required this.name,
    required this.branch,
    required this.location,
  });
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
  late final TextEditingController _branchController;
  late final TextEditingController _locationController;

  @override
  void initState() {
    super.initState();
    final store = widget.initialStore;
    _nameController = TextEditingController(text: store?.name ?? '');
    _branchController = TextEditingController(text: store?.branch ?? '');
    _locationController = TextEditingController(text: store?.location ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _branchController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      StoreFormValues(
        name: _nameController.text.trim(),
        branch: _branchController.text.trim(),
        location: _locationController.text.trim(),
      ),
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
              const SizedBox(height: 12),
              TextFormField(
                controller: _branchController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Branch (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Location (optional)',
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

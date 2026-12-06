import 'package:material_ui/material_ui.dart';

import '../../data/models/store_model.dart';

class StoreListItem extends StatelessWidget {
  final Store store;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const StoreListItem({
    super.key,
    required this.store,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final details = [store.branch, store.location]
        .whereType<String>()
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .join(' · ');
    return Card(
      color: const Color(0xFFF5FAF5),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFDDF2E1),
          child: Icon(Icons.store, color: Color(0xFF58B86B)),
        ),
        title: Text(
          store.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(details.isEmpty ? 'View products' : details),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Delete store',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, color: Colors.red),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF58B86B)),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

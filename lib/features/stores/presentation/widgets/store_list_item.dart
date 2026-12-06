import 'package:material_ui/material_ui.dart';

import '../../data/models/store_model.dart';

class StoreListItem extends StatelessWidget {
  final Store store;
  final VoidCallback onTap;

  const StoreListItem({
    super.key,
    required this.store,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFF5FAF5),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFDDF2E1),
          child: Icon(Icons.store, color: Color(0xFF58B86B)),
        ),
        title: Text(
          store.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: const Text('View products'),
        trailing: const Icon(
          Icons.chevron_right,
          color: Color(0xFF58B86B),
        ),
        onTap: onTap,
      ),
    );
  }
}

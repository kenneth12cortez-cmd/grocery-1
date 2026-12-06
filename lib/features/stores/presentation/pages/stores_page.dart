import 'package:material_ui/material_ui.dart';

import '../../../calculator/presentation/pages/calculator_page.dart';
import '../../data/models/store_model.dart';
import '../../logic/stores_controller.dart';
import '../widgets/store_list_item.dart';
import 'store_products_page.dart';

class StoresPage extends StatefulWidget {
  const StoresPage({super.key});

  @override
  State<StoresPage> createState() => _StoresPageState();
}

class _StoresPageState extends State<StoresPage> {
  late final StoresController controller;

  @override
  void initState() {
    super.initState();
    controller = StoresController();
    controller.loadStores();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void openStore(Store store) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            StoreProductsPage(storeId: store.id, storeName: store.name),
      ),
    );
  }

  Future<void> addStore() async {
    final nameController = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Store'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Store Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) return;
              Navigator.pop(dialogContext, nameController.text.trim());
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    nameController.dispose();

    if (name == null || !mounted) return;

    final success = await controller.addStore(name);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Store added successfully.'
              : controller.error ?? 'Failed to add store.',
        ),
      ),
    );
  }

  Future<void> deleteStore(Store store) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Store'),
        content: Text(
          'Are you sure you want to delete ${store.name}?\n\n'
          'Its products will also be deleted. Stores with price reports cannot be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await controller.deleteStore(store.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Store deleted successfully.'
              : controller.error ?? 'Failed to delete store.',
        ),
      ),
    );
  }

  Widget _buildStoreList() {
    if (controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF58B86B)),
      );
    }

    if (controller.error != null && controller.stores.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Unable to load stores.'),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: controller.loadStores,
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (controller.stores.isEmpty) {
      return const Center(child: Text('No stores available yet.'));
    }

    final stores = controller.filteredStores;

    if (stores.isEmpty) {
      final emptyState = const Center(child: Text('No matching stores found.'));
      if (controller.error == null) return emptyState;
      return Column(
        children: [
          _loadErrorBanner(),
          Expanded(child: emptyState),
        ],
      );
    }

    final storeList = ListView.builder(
      itemCount: stores.length,
      itemBuilder: (context, index) {
        final store = stores[index];

        return StoreListItem(
          store: store,
          onTap: () => openStore(store),
          onDelete: controller.isMutating ? null : () => deleteStore(store),
        );
      },
    );
    if (controller.error == null) return storeList;
    return Column(
      children: [
        _loadErrorBanner(),
        Expanded(child: storeList),
      ],
    );
  }

  Widget _loadErrorBanner() {
    return MaterialBanner(
      content: Text('Failed to refresh stores: ${controller.error}'),
      actions: [
        TextButton(
          onPressed: controller.loadStores,
          child: const Text('Retry'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            'Stores',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              tooltip: 'Unit price calculator',
              icon: const Icon(Icons.calculate_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CalculatorPage(),
                  ),
                );
              },
            ),
            IconButton(
              tooltip: 'Add Store',
              onPressed: controller.isLoading || controller.isMutating
                  ? null
                  : addStore,
              icon: const Icon(Icons.add, color: Color(0xFF38A653)),
            ),
          ],
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Available Stores',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Browse stores and compare their reported prices.',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 20),
              TextField(
                onChanged: controller.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search stores...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(child: _buildStoreList()),
            ],
          ),
        ),
      ),
    );
  }
}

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

  Widget _buildStoreList() {
    if (controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF58B86B)),
      );
    }

    if (controller.error != null) {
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

    return ListView.builder(
      itemCount: controller.stores.length,
      itemBuilder: (context, index) {
        final store = controller.stores[index];
        return StoreListItem(store: store, onTap: () => openStore(store));
      },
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
              Expanded(child: _buildStoreList()),
            ],
          ),
        ),
      ),
    );
  }
}

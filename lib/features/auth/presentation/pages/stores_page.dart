
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'store_products_page.dart';

class StoresPage extends StatefulWidget {
  const StoresPage({super.key});

  @override
  State<StoresPage> createState() => _StoresPageState();
}

class _StoresPageState extends State<StoresPage> {
  late Future<List<Map<String, dynamic>>> storesFuture;

  @override
  void initState() {
    super.initState();
    storesFuture = loadStores();
  }

  // Load stores from Supabase
  Future<List<Map<String, dynamic>>> loadStores() async {
    final stores = await Supabase.instance.client
        .from('stores')
        .select('id, name')
        .order('id');

    return stores;
  }

  // Refresh the store list
  void refreshStores() {
    setState(() {
      storesFuture = loadStores();
    });
  }

  // Open the selected store's product page
  void openStore(int storeId, String storeName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StoreProductsPage(
          storeId: storeId,
          storeName: storeName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Stores',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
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
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Browse stores and compare their reported prices.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),

            // Display stores from Supabase
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: storesFuture,
                builder: (context, snapshot) {

                  // Loading state
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF58B86B),
                      ),
                    );
                  }

                  // Error state
                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Unable to load stores.'),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: refreshStores,
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    );
                  }

                  final stores = snapshot.data ?? [];

                  // Empty state
                  if (stores.isEmpty) {
                    return const Center(
                      child: Text('No stores available yet.'),
                    );
                  }

                  // Display available stores
                  return ListView.builder(
                    itemCount: stores.length,
                    itemBuilder: (context, index) {
                      final store = stores[index];
                      final storeId = store['id'] as int;
                      final storeName =
                          store['name']?.toString() ?? 'Unnamed Store';

                      return Card(
                        color: const Color(0xFFF5FAF5),
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFDDF2E1),
                            child: Icon(
                              Icons.store,
                              color: Color(0xFF58B86B),
                            ),
                          ),
                          title: Text(
                            storeName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: const Text('View products'),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: Color(0xFF58B86B),
                          ),

                          // Navigate to the selected store
                          onTap: () {
                            openStore(storeId, storeName);
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

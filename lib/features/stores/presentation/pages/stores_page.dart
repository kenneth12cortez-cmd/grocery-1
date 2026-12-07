import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_ui_components.dart';
import '../../data/models/store_model.dart';
import '../../logic/stores_controller.dart';
import '../widgets/add_store_dialog.dart';
import '../widgets/store_list_item.dart';
import 'store_details_page.dart';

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

  Future<void> openStore(Store store) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => StoreDetailsPage(store: store)),
    );
    if (mounted) await controller.loadStores();
  }

  Future<void> addStore() async {
    final values = await showDialog<StoreFormValues>(
      context: context,
      builder: (context) => const AddStoreDialog(),
    );
    if (values == null || !mounted) return;

    final success = await controller.addStore(values.name, emoji: values.emoji);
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

  Widget _refreshableState(Widget child, double height) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [SizedBox(height: height, child: child)],
  );

  Widget _buildContent() {
    return RefreshIndicator(
      onRefresh: controller.loadStores,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (controller.isLoading && controller.stores.isEmpty) {
            return _refreshableState(
              const Center(child: CircularProgressIndicator()),
              constraints.maxHeight,
            );
          }
          if (controller.error != null && controller.stores.isEmpty) {
            return _refreshableState(
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Could not load stores.\n${controller.error}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: controller.loadStores,
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                ),
              ),
              constraints.maxHeight,
            );
          }
          if (controller.stores.isEmpty) {
            return _refreshableState(
              const Center(child: Text('No stores available yet.')),
              constraints.maxHeight,
            );
          }

          final stores = controller.filteredStores;
          if (stores.isEmpty) {
            return _refreshableState(
              const Center(child: Text('No matching stores found.')),
              constraints.maxHeight,
            );
          }
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: stores.length,
            itemBuilder: (context, index) {
              final store = stores[index];
              return StoreListItem(
                store: store,
                summary: controller.summaryForStore(store.id),
                onTap: () => openStore(store),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => Scaffold(
        appBar: AppBar(title: const Text('Stores')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                onChanged: controller.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search stores...',
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            if (controller.error != null && controller.stores.isNotEmpty)
              MaterialBanner(
                content: Text('Could not refresh stores: ${controller.error}'),
                actions: [
                  TextButton(
                    onPressed: controller.loadStores,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            Expanded(child: _buildContent()),
          ],
        ),
        floatingActionButton: AppPrimaryFab(
          onPressed: controller.isLoading || controller.isMutating
              ? null
              : addStore,
          label: 'Add Store',
        ),
      ),
    );
  }
}

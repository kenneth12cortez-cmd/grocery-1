import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../calculator/presentation/pages/calculator_page.dart';
import '../../../price_reports/presentation/pages/add_price_report_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../products/presentation/pages/product_details_page.dart';
import '../../../products/presentation/pages/products_page.dart';
import '../../../stores/data/models/product_model.dart';
import '../../../stores/presentation/pages/stores_page.dart';
import '../../data/dashboard_repository.dart';
import '../../logic/dashboard_controller.dart';
import '../widgets/dashboard_header.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final DashboardController controller;

  @override
  void initState() {
    super.initState();
    controller = DashboardController();
    unawaited(controller.loadDashboard());
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _navigate(Widget page, {bool refreshOnReturn = true}) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (context) => page),
    );
    if (refreshOnReturn && mounted) await controller.loadDashboard();
  }

  Future<void> _openProduct(Product product) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => ProductDetailsPage(product: product),
      ),
    );
    if (mounted) await controller.loadDashboard();
  }

  Widget _buildBody() {
    final data = controller.data;
    if (data == null && controller.isLoading) {
      return ListView(
        physics: AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 400,
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }
    if (data == null && controller.error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 100),
          const Icon(Icons.cloud_off_outlined, size: 44, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            'Could not load your dashboard.\n${controller.error}',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Center(
            child: OutlinedButton(
              onPressed: controller.loadDashboard,
              child: const Text('Try Again'),
            ),
          ),
        ],
      );
    }

    if (data == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 100),
          const Center(child: CircularProgressIndicator()),
        ],
      );
    }

    final dashboard = data;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
      children: [
        DashboardHeader(
          brandName: controller.brandName,
          onProfileTap: () =>
              unawaited(_navigate(const ProfilePage(), refreshOnReturn: false)),
        ),
        const SizedBox(height: 24),
        const Text(
          'Your price-tracking hub',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        const Text(
          'Track prices and find the best value for your groceries.',
          style: TextStyle(color: Colors.black54, fontSize: 14),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 54,
          child: ElevatedButton.icon(
            onPressed: () => unawaited(_navigate(const AddPriceReportPage())),
            icon: const Icon(Icons.add),
            label: const Text(
              'Log a Price',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF38A653),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            _QuickLink(
              title: 'Products',
              icon: Icons.shopping_basket_outlined,
              onTap: () => unawaited(_navigate(const ProductsPage())),
            ),
            const SizedBox(width: 10),
            _QuickLink(
              title: 'Stores',
              icon: Icons.store_outlined,
              onTap: () => unawaited(_navigate(const StoresPage())),
            ),
            const SizedBox(width: 10),
            _QuickLink(
              title: 'Sulit\nCalculator',
              icon: Icons.calculate_outlined,
              onTap: () => unawaited(_navigate(const CalculatorPage())),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const _SectionHeading(title: 'At a glance'),
        const SizedBox(height: 10),
        Row(
          children: [
            _MetricCard(label: 'Products', value: dashboard.productCount),
            const SizedBox(width: 8),
            _MetricCard(label: 'Stores', value: dashboard.storeCount),
            const SizedBox(width: 8),
            _MetricCard(label: 'Price Logs', value: dashboard.priceLogCount),
          ],
        ),
        if (controller.error != null) ...[
          const SizedBox(height: 12),
          _InlineError(message: controller.error!),
        ],
        if (dashboard.shrinkflationProducts.isNotEmpty) ...[
          const SizedBox(height: 18),
          _ShrinkflationBanner(
            count: dashboard.shrinkflationProducts.length,
            onTap: () {
              if (dashboard.shrinkflationProducts.length == 1) {
                unawaited(_openProduct(dashboard.shrinkflationProducts.single));
              } else {
                unawaited(_navigate(const ProductsPage()));
              }
            },
          ),
        ],
        if (dashboard.topSavings.isNotEmpty) ...[
          const SizedBox(height: 22),
          const _SectionHeading(title: 'Top cross-store savings'),
          const SizedBox(height: 10),
          for (final saving in dashboard.topSavings)
            _SavingsCard(
              saving: saving,
              onTap: () => unawaited(_openProduct(saving.product)),
            ),
        ],
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(child: _SectionHeading(title: 'Recent price logs')),
            if (dashboard.recentEntries.isNotEmpty)
              TextButton(
                onPressed: () => unawaited(_navigate(const ProductsPage())),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF258642),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text('See All'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (dashboard.recentEntries.isEmpty)
          const _EmptyLogsCard()
        else
          for (final entry in dashboard.recentEntries)
            _RecentPriceCard(
              entry: entry,
              onTap: () => unawaited(_openProduct(entry.product)),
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
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: controller.loadDashboard,
            child: _buildBody(),
          ),
        ),
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickLink({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        color: Colors.white,
        elevation: 1,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFE8E8E8)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 21,
                  backgroundColor: const Color(0xFFE8F6EB),
                  child: Icon(icon, color: const Color(0xFF38A653), size: 22),
                ),
                const SizedBox(height: 7),
                Text(
                  title,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final int value;

  const _MetricCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8E8E8)),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF258642),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.black54, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;

  const _SectionHeading({required this.title});

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
  );
}

class _ShrinkflationBanner extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _ShrinkflationBanner({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final itemLabel = count == 1 ? 'item' : 'items';
    return Card(
      color: const Color(0xFFFFF8E9),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFFFE2AA)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Color(0xFF9A5A00)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Shrinkflation detected on $count $itemLabel — Tap to view',
                  style: const TextStyle(
                    color: Color(0xFF805000),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFF9A5A00)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavingsCard extends StatelessWidget {
  final DashboardSavings saving;
  final VoidCallback onTap;

  const _SavingsCard({required this.saving, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE8E8E8)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFE8F6EB),
                child: Icon(Icons.savings_outlined, color: Color(0xFF38A653)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      saving.product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Best at ${saving.bestStoreName} · '
                      '${Formatters.currency(saving.bestUnitPrice)} / '
                      '${saving.unitLabel}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF258642),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Save up to ${saving.savingsPercent.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Color(0xFF258642),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentPriceCard extends StatelessWidget {
  final DashboardPriceEntry entry;
  final VoidCallback onTap;

  const _RecentPriceCard({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final unitPrice = entry.calculation.displayUnitPrice;
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE8E8E8)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFE8F6EB),
                child: Icon(
                  Icons.receipt_long_outlined,
                  color: Color(0xFF38A653),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${entry.storeName} · '
                      '${Formatters.currency(entry.report.price)} · '
                      '${entry.packBreakdown}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${unitPrice == null ? 'Unit price unavailable' : '${Formatters.currency(unitPrice)} / ${entry.calculation.displayUnitLabel}'}'
                      ' · ${_formatDate(entry.report.recordedAt)}',
                      style: const TextStyle(
                        color: Color(0xFF258642),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

class _EmptyLogsCard extends StatelessWidget {
  const _EmptyLogsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FBF9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: const Column(
        children: [
          CircleAvatar(
            backgroundColor: Color(0xFFE8F6EB),
            child: Icon(Icons.price_check_outlined, color: Color(0xFF38A653)),
          ),
          SizedBox(height: 10),
          Text(
            'No price logs yet',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),
          Text(
            'Log your first grocery price to start comparing value.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;

  const _InlineError({required this.message});

  @override
  Widget build(BuildContext context) => Text(
    'Could not refresh dashboard: $message',
    style: const TextStyle(color: Colors.red, fontSize: 12),
  );
}

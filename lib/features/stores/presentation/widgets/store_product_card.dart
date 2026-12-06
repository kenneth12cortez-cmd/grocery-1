import 'package:material_ui/material_ui.dart';

import '../../../price_reports/data/models/price_report_model.dart';
import '../../data/models/product_model.dart';
import 'price_report_item.dart';

class StoreProductCard extends StatelessWidget {
  final Product product;
  final List<PriceReport> reports;
  final VoidCallback onTap;

  const StoreProductCard({
    super.key,
    required this.product,
    required this.reports,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE8E8E8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE8F6EB),
                child: Icon(
                  Icons.shopping_basket,
                  color: Color(0xFF38A653),
                ),
              ),
              title: Text(
                product.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(product.brand ?? ''),
              trailing: const Icon(
                Icons.add_circle_outline,
                color: Color(0xFF58B86B),
              ),
              onTap: onTap,
            ),
            const Divider(),
            const Text(
              'Reported Prices',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            if (reports.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8, bottom: 4),
                child: Text(
                  'No prices reported yet.',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
              )
            else
              ...reports.map((report) => PriceReportItem(report: report)),
          ],
        ),
      ),
    );
  }
}

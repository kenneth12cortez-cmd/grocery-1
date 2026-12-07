import 'package:material_ui/material_ui.dart';

class ProfileActivitySection extends StatelessWidget {
  final int? productCount;
  final int? storeCount;
  final int? priceEntryCount;

  const ProfileActivitySection({
    super.key,
    required this.productCount,
    required this.storeCount,
    required this.priceEntryCount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE8E8E8)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Row(
          children: [
            _ActivityMetric(
              label: 'Products',
              value: productCount,
              icon: Icons.shopping_basket_outlined,
            ),
            _ActivityMetric(
              label: 'Stores',
              value: storeCount,
              icon: Icons.store_outlined,
            ),
            _ActivityMetric(
              label: 'Price Entries',
              value: priceEntryCount,
              icon: Icons.receipt_long_outlined,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityMetric extends StatelessWidget {
  final String label;
  final int? value;
  final IconData icon;

  const _ActivityMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFFE8F6EB),
            child: Icon(icon, size: 19, color: const Color(0xFF38A653)),
          ),
          const SizedBox(height: 8),
          Text(
            value?.toString() ?? '—',
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

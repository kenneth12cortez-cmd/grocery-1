import 'package:material_ui/material_ui.dart';

import '../../../calculator/presentation/pages/calculator_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../products/presentation/pages/products_page.dart';
import '../../../stores/presentation/pages/stores_page.dart';
import '../../logic/dashboard_controller.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_store_card.dart';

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
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfilePage()),
    );
  }

  void openStores() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const StoresPage()),
    );
  }

  void openProducts() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProductsPage()),
    );
  }

  void openCalculator() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CalculatorPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DashboardHeader(
                  brandName: controller.brandName,
                  onProfileTap: openProfile,
                ),
                const SizedBox(height: 35),
                Text(
                  controller.welcomeMessage,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  controller.description,
                  style: const TextStyle(color: Colors.grey, fontSize: 15),
                ),
                const SizedBox(height: 30),
                Text(
                  controller.exploreTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                DashboardStoreCard(
                  title: controller.storesTitle,
                  description: controller.storesDescription,
                  onTap: openStores,
                ),
                const SizedBox(height: 12),
                DashboardStoreCard(
                  title: 'Compare Products',
                  description: 'Find the best unit prices across stores',
                  onTap: openProducts,
                ),
                const SizedBox(height: 12),
                DashboardStoreCard(
                  title: 'Unit Price Calculator',
                  description: 'Compare package sizes and find better value',
                  icon: Icons.calculate_outlined,
                  onTap: openCalculator,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

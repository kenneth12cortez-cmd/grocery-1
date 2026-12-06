import 'package:material_ui/material_ui.dart';

import '../../../price_reports/presentation/pages/add_price_report_page.dart';
import '../../logic/calculator_controller.dart';
import '../widgets/unit_calculator_card.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  late final CalculatorController controller;

  @override
  void initState() {
    super.initState();
    controller = CalculatorController();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => Scaffold(
        appBar: AppBar(title: const Text('Unit Price Calculator')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Compare package sizes and find the better value while shopping.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            UnitCalculatorCard(
              priceText: controller.priceText,
              itemCountText: controller.itemCountText,
              sizePerItemText: controller.sizePerItemText,
              measurement: controller.measurement,
              calculation: controller.unitPricePreview,
              onPriceChanged: controller.setPriceText,
              onItemCountChanged: controller.setItemCountText,
              onSizePerItemChanged: controller.setSizePerItemText,
              onMeasurementChanged: controller.setMeasurement,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddPriceReportPage(
                      price: controller.priceText,
                      itemCount: controller.itemCountText,
                      sizePerItem: controller.sizePerItemText,
                      measurement: controller.measurement,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save as Price Entry'),
            ),
          ],
        ),
      ),
    );
  }
}

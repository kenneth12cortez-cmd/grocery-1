import 'package:material_ui/material_ui.dart';

import '../../logic/add_price_report_controller.dart';
import '../widgets/add_price_report_form.dart';

class AddPriceReportPage extends StatefulWidget {
  final int storeId;
  final String storeName;
  final int productId;
  final String productName;
  final String brand;

  const AddPriceReportPage({
    super.key,
    required this.storeId,
    required this.storeName,
    required this.productId,
    required this.productName,
    required this.brand,
  });

  @override
  State<AddPriceReportPage> createState() => _AddPriceReportPageState();
}

class _AddPriceReportPageState extends State<AddPriceReportPage> {
  late final AddPriceReportController controller;
  final formKey = GlobalKey<FormState>();
  final priceController = TextEditingController();
  final notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = AddPriceReportController(
      storeId: widget.storeId,
      productId: widget.productId,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    priceController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> submitReport() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    final success = await controller.submitReport(
      priceText: priceController.text,
      notes: notesController.text,
    );
    if (!mounted) return;

    final message = controller.message;
    if (message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }

    if (success) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Add Price Report'),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: AddPriceReportForm(
          formKey: formKey,
          priceController: priceController,
          notesController: notesController,
          productName: widget.productName,
          brand: widget.brand,
          storeName: widget.storeName,
          isSubmitting: controller.isSubmitting,
          onSubmit: submitReport,
        ),
      ),
    );
  }
}

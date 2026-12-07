import 'package:material_ui/material_ui.dart';

import '../../data/models/price_report_model.dart';
import '../../logic/add_price_report_controller.dart';
import '../widgets/add_price_report_form.dart';
import '../../../stores/presentation/widgets/add_store_dialog.dart';

class AddPriceReportPage extends StatefulWidget {
  final int? storeId;
  final String? storeName;
  final int? productId;
  final String? productName;
  final String? brand;
  final String? price;
  final String? itemCount;
  final String? sizePerItem;
  final bool? totalPackMode;
  final String? measurement;
  final PriceReport? existingEntry;
  final AddPriceReportController? controller;

  const AddPriceReportPage({
    super.key,
    this.storeId,
    this.storeName,
    this.productId,
    this.productName,
    this.brand,
    this.price,
    this.itemCount,
    this.sizePerItem,
    this.totalPackMode,
    this.measurement,
    this.existingEntry,
    this.controller,
  });

  @override
  State<AddPriceReportPage> createState() => _AddPriceReportPageState();
}

class _AddPriceReportPageState extends State<AddPriceReportPage> {
  late final AddPriceReportController controller;

  @override
  void initState() {
    super.initState();
    controller =
        widget.controller ??
        AddPriceReportController(
          storeId: widget.storeId,
          productId: widget.productId,
          price: widget.price,
          itemCount: widget.itemCount,
          sizePerItem: widget.sizePerItem,
          totalPackMode: widget.totalPackMode,
          measurement: widget.measurement,
          productName: widget.productName,
          brand: widget.brand,
          existingEntry: widget.existingEntry,
        );
    if (widget.controller == null) controller.loadFormOptions();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: controller.recordedAt,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (selected != null) controller.setRecordedAt(selected);
  }

  Future<void> _submitReport() async {
    final success = await controller.submitReport(
      priceText: controller.priceText,
      notes: controller.notesText,
      itemCountText: controller.itemCountText,
      sizePerItemText: controller.sizePerItemText,
      totalPackMode: controller.totalPackMode,
      measurement: controller.measurement,
    );
    if (!mounted) return;

    final message = controller.message;
    if (message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }

    if (success) Navigator.pop(context, true);
  }

  Future<void> _addStore() async {
    final values = await showDialog<StoreFormValues>(
      context: context,
      builder: (context) => const AddStoreDialog(),
    );
    if (values == null || !mounted) return;

    await controller.createStore(values.name, emoji: values.emoji);
    if (!mounted) return;
    final message = controller.message;
    if (message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(
            widget.existingEntry == null
                ? 'Add Price Entry'
                : 'Edit Price Entry',
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: AddPriceReportForm(
          controller: controller,
          onSubmit: _submitReport,
          onPickDate: _pickDate,
          onAddStore: _addStore,
        ),
      ),
    );
  }
}

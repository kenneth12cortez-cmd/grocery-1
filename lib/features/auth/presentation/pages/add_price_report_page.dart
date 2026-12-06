
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
  final formKey = GlobalKey<FormState>();

  final priceController = TextEditingController();
  final notesController = TextEditingController();

  bool isSubmitting = false;

  @override
  void dispose() {
    priceController.dispose();
    notesController.dispose();
    super.dispose();
  }

  // Submit the price report to Supabase
  Future<void> submitReport() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in before submitting a report.'),
        ),
      );
      return;
    }

    final price = double.parse(priceController.text);

    setState(() {
      isSubmitting = true;
    });

    try {
      await Supabase.instance.client.from('price_records').insert({
        'owner_id': user.id,
        'product_id': widget.productId,
        'store_id': widget.storeId,
        'price': price,
        'item_count': 1,
        'size_per_item': 1,
        'measurement': 'pcs',
        'total_size': 1,
        'unit_price': price,
        'created_at': DateTime.now().toIso8601String().split('T').first,
        'notes': notesController.text.trim().isEmpty
            ? null
            : notesController.text.trim(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Price report submitted successfully!'),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit report: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Add Price Report'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Selected product information
              Text(
                widget.productName,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                widget.brand,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                widget.storeName,
                style: const TextStyle(
                  color: Color(0xFF58B86B),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 25),

              // Product price
              const Text(
                'Price (₱)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  hintText: 'Example: 85.50',
                  border: OutlineInputBorder(),
                  prefixText: '₱ ',
                ),
                validator: (value) {
                  final price = double.tryParse(value ?? '');

                  if (price == null || price <= 0) {
                    return 'Enter a valid price.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Optional notes
              const Text(
                'Notes (Optional)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Add additional information...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 30),

              // Submit price report
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF58B86B),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: isSubmitting
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'Submit Price Report',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

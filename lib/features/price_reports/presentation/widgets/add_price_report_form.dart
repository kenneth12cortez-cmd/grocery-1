import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/validators.dart';

class AddPriceReportForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController priceController;
  final TextEditingController notesController;
  final String productName;
  final String brand;
  final String storeName;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  const AddPriceReportForm({
    super.key,
    required this.formKey,
    required this.priceController,
    required this.notesController,
    required this.productName,
    required this.brand,
    required this.storeName,
    required this.isSubmitting,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              productName,
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              brand,
              style: const TextStyle(color: Colors.grey, fontSize: 15),
            ),
            const SizedBox(height: 5),
            Text(
              storeName,
              style: const TextStyle(
                color: Color(0xFF58B86B),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 25),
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
              validator: Validators.price,
            ),
            const SizedBox(height: 20),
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
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : onSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF58B86B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Submit Price Report',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

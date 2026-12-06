class PriceReport {
  final int productId;
  final double price;
  final String? notes;
  final String date;

  const PriceReport({
    required this.productId,
    required this.price,
    required this.notes,
    required this.date,
  });

  factory PriceReport.fromJson(Map<String, dynamic> json) {
    return PriceReport(
      productId: json['product_id'] as int,
      price: (json['price'] as num).toDouble(),
      notes: json['notes'] as String?,
      date: json['created_at']?.toString() ?? '',
    );
  }
}

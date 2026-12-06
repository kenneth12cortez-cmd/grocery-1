class CalculationHistoryItem {
  final String label;
  final double price;
  final int packCount;
  final double sizePerPack;
  final bool totalPackMode;
  final String unit;
  final double totalBaseSize;
  final double baseUnitPrice;
  final double normalizedUnitPrice;
  final String normalizedUnitLabel;
  final DateTime timestamp;

  const CalculationHistoryItem({
    required this.label,
    required this.price,
    required this.packCount,
    required this.sizePerPack,
    this.totalPackMode = false,
    required this.unit,
    required this.totalBaseSize,
    required this.baseUnitPrice,
    required this.normalizedUnitPrice,
    required this.normalizedUnitLabel,
    required this.timestamp,
  });

  String get baseUnit {
    switch (unit) {
      case 'g':
      case 'kg':
      case 'oz':
      case 'lb':
        return 'g';
      case 'ml':
      case 'L':
      case 'l':
      case 'fl oz':
        return 'ml';
      case 'pcs':
        return 'pcs';
      default:
        return '';
    }
  }

  factory CalculationHistoryItem.fromJson(Map<String, dynamic> json) {
    return CalculationHistoryItem(
      label: json['label'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      packCount: (json['packCount'] as num).toInt(),
      sizePerPack: (json['sizePerPack'] as num).toDouble(),
      totalPackMode: json['totalPackMode'] as bool? ?? false,
      unit: json['unit'] as String,
      totalBaseSize: (json['totalBaseSize'] as num).toDouble(),
      baseUnitPrice: (json['baseUnitPrice'] as num).toDouble(),
      normalizedUnitPrice: (json['normalizedUnitPrice'] as num).toDouble(),
      normalizedUnitLabel: json['normalizedUnitLabel'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, Object> toJson() => {
    'label': label,
    'price': price,
    'packCount': packCount,
    'sizePerPack': sizePerPack,
    'totalPackMode': totalPackMode,
    'unit': unit,
    'totalBaseSize': totalBaseSize,
    'baseUnitPrice': baseUnitPrice,
    'normalizedUnitPrice': normalizedUnitPrice,
    'normalizedUnitLabel': normalizedUnitLabel,
    'timestamp': timestamp.toIso8601String(),
  };
}

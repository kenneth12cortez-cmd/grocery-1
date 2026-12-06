import '../../../../core/utils/unit_converter.dart';

class PriceReport {
  final int? id;
  final String? ownerId;
  final int productId;
  final int? storeId;
  final double price;
  final int itemCount;
  final double sizePerItem;
  final String measurement;
  final double unitPrice;
  final double totalSize;
  final DateTime recordedAt;
  final DateTime? createdAt;
  final String date;
  final String? notes;
  final String? name;
  final String? brand;
  final String baseUnit;

  String get unit => measurement;
  double get totalBaseSize => totalSize;

  factory PriceReport({
    int? id,
    String? ownerId,
    required int productId,
    int? storeId,
    required double price,
    int itemCount = 1,
    double sizePerItem = 1,
    String measurement = 'g',
    double? unitPrice,
    double? totalSize,
    DateTime? recordedAt,
    DateTime? createdAt,
    String? notes,
    String? date,
    double? totalBaseSize,
    String? baseUnit,
    String? name,
    String? brand,
  }) {
    final calculation = const UnitConverter().calculate(
      price: price,
      itemCount: itemCount,
      sizePerItem: sizePerItem,
      unit: measurement,
    );
    final resolvedSize =
        totalSize ?? totalBaseSize ?? calculation.totalBaseSize;
    final resolvedUnitPrice =
        unitPrice ??
        (totalSize != null || totalBaseSize != null
            ? (resolvedSize > 0 ? price / resolvedSize : 0.0)
            : calculation.pricePerBaseUnit);
    final resolvedRecordedAt =
        recordedAt ?? DateTime.tryParse(date ?? '') ?? DateTime.now();

    return PriceReport._(
      id: id,
      ownerId: ownerId,
      productId: productId,
      storeId: storeId,
      price: price,
      itemCount: itemCount,
      sizePerItem: sizePerItem,
      measurement: measurement,
      unitPrice: resolvedUnitPrice,
      totalSize: resolvedSize,
      recordedAt: resolvedRecordedAt,
      createdAt: createdAt,
      date: date ?? resolvedRecordedAt.toIso8601String(),
      notes: notes,
      name: name,
      brand: brand,
      baseUnit: _normalizeBaseUnit(baseUnit ?? calculation.baseUnit),
    );
  }

  const PriceReport._({
    required this.id,
    required this.ownerId,
    required this.productId,
    required this.storeId,
    required this.price,
    required this.itemCount,
    required this.sizePerItem,
    required this.measurement,
    required this.unitPrice,
    required this.totalSize,
    required this.recordedAt,
    required this.createdAt,
    required this.date,
    required this.notes,
    required this.name,
    required this.brand,
    required this.baseUnit,
  });

  factory PriceReport.fromMap(Map<String, dynamic> map) {
    final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    final recordedAt =
        DateTime.tryParse(map['recorded_at'] as String? ?? '') ?? epoch;
    return PriceReport(
      id: (map['id'] as num?)?.toInt(),
      ownerId: (map['owner_id'] as String?) ?? '',
      productId: (map['product_id'] as num?)?.toInt() ?? 0,
      storeId: (map['store_id'] as num?)?.toInt(),
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      itemCount: (map['item_count'] as num?)?.toInt() ?? 1,
      sizePerItem: (map['size_per_item'] as num?)?.toDouble() ?? 1.0,
      measurement: (map['measurement'] as String?) ?? 'g',
      unitPrice: (map['unit_price'] as num?)?.toDouble() ?? 0.0,
      totalSize: (map['total_size'] as num?)?.toDouble() ?? 0.0,
      recordedAt: recordedAt,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ?? epoch,
      date: recordedAt.toIso8601String(),
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toInsertMap({required String ownerId}) => {
    'owner_id': ownerId,
    'product_id': productId,
    'store_id': storeId,
    'price': price,
    'item_count': itemCount,
    'size_per_item': sizePerItem,
    'measurement': measurement,
    'total_size': totalSize,
    'unit_price': unitPrice,
    'notes': notes,
    'recorded_at': recordedAt.toIso8601String(),
  };
}

String _normalizeBaseUnit(String unit) {
  switch (unit.trim()) {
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

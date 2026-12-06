import '../../../../core/utils/database_value_parser.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../stores/data/models/product_model.dart';
import '../../../stores/data/models/store_model.dart';

class PriceReport {
  final int? id;
  final String ownerId;
  final int productId;
  final int storeId;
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
  final Product? product;
  final Store? store;

  String get unit => measurement;
  double get totalBaseSize => totalSize;

  factory PriceReport({
    int? id,
    String ownerId = '',
    required int productId,
    required int storeId,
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
    Product? product,
    Store? store,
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
      name: name ?? product?.name,
      brand: brand ?? product?.brand,
      product: product,
      store: store,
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
    required this.product,
    required this.store,
    required this.baseUnit,
  });

  factory PriceReport.fromMap(Map<String, dynamic> map) {
    final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    final recordedAt =
        DatabaseValueParser.dateTime(map['recorded_at']) ?? epoch;
    final product = _joinedRecord<Product>(map['product'], Product.fromMap);
    final store = _joinedRecord<Store>(map['store'], Store.fromMap);
    return PriceReport(
      id: DatabaseValueParser.integer(map['id']),
      ownerId: DatabaseValueParser.string(map['owner_id']) ?? '',
      productId: DatabaseValueParser.integer(map['product_id']) ?? 0,
      storeId: DatabaseValueParser.integer(map['store_id']) ?? 0,
      price: DatabaseValueParser.decimal(map['price']) ?? 0.0,
      itemCount: DatabaseValueParser.integer(map['item_count']) ?? 1,
      sizePerItem: DatabaseValueParser.decimal(map['size_per_item']) ?? 1.0,
      measurement: DatabaseValueParser.string(map['measurement']) ?? 'g',
      unitPrice: DatabaseValueParser.decimal(map['unit_price']) ?? 0.0,
      totalSize: DatabaseValueParser.decimal(map['total_size']) ?? 0.0,
      recordedAt: recordedAt,
      createdAt: DatabaseValueParser.dateTime(map['created_at']) ?? epoch,
      date: recordedAt.toIso8601String(),
      notes: DatabaseValueParser.string(map['notes']),
      name: DatabaseValueParser.string(map['product_name']) ?? product?.name,
      brand: DatabaseValueParser.string(map['brand']) ?? product?.brand,
      product: product,
      store: store,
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

T? _joinedRecord<T>(dynamic value, T Function(Map<String, dynamic>) fromMap) {
  if (value is! Map) return null;
  return fromMap(Map<String, dynamic>.from(value));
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

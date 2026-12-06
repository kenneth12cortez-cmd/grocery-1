class DatabaseValueParser {
  const DatabaseValueParser._();

  static int? integer(Object? value) {
    if (value is int) return value;
    if (value is num && value.isFinite && value == value.roundToDouble()) {
      return value.toInt();
    }
    return value is String ? int.tryParse(value) : null;
  }

  static double? decimal(Object? value) {
    if (value is num && value.isFinite) return value.toDouble();
    return value is String ? double.tryParse(value) : null;
  }

  static String? string(Object? value) => value is String ? value : null;

  static DateTime? dateTime(Object? value) {
    if (value is DateTime) return value;
    final text = string(value);
    return text == null ? null : DateTime.tryParse(text);
  }
}

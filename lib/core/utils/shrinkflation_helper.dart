import '../../features/price_reports/data/models/price_report_model.dart';

class ShrinkflationAlert {
  final PriceReport previous;
  final PriceReport current;
  final double sizeDropPercent;
  final double unitPriceIncreasePercent;
  final String summaryMessage;

  const ShrinkflationAlert({
    required this.previous,
    required this.current,
    required this.sizeDropPercent,
    required this.unitPriceIncreasePercent,
    required this.summaryMessage,
  });

  PriceReport get previousEntry => previous;
  PriceReport get currentEntry => current;
}

class ShrinkflationHelper {
  const ShrinkflationHelper();

  ShrinkflationAlert? detectLatestShrinkflation(List<PriceReport> entries) {
    final events = detectAllShrinkflationEvents(entries);
    return events.isEmpty ? null : events.last;
  }

  List<ShrinkflationAlert> detectAllShrinkflationEvents(
    List<PriceReport> entries,
  ) {
    final alerts = <ShrinkflationAlert>[];
    final groups = <String, List<PriceReport>>{};

    for (final entry in entries) {
      final key = _entryKey(entry);
      groups.putIfAbsent(key, () => <PriceReport>[]).add(entry);
    }

    for (final group in groups.values) {
      group.sort((a, b) => _recordedAt(a).compareTo(_recordedAt(b)));
      for (var i = 1; i < group.length; i++) {
        final alert = _compare(group[i - 1], group[i]);
        if (alert != null) {
          alerts.add(alert);
        }
      }
    }

    alerts.sort(
      (a, b) => _recordedAt(a.current).compareTo(_recordedAt(b.current)),
    );
    return alerts;
  }

  ShrinkflationAlert? _compare(PriceReport previous, PriceReport current) {
    final previousSize = previous.totalBaseSize;
    final currentSize = current.totalBaseSize;
    final previousBaseUnit = _normalizeBaseUnit(previous.baseUnit);
    final currentBaseUnit = _normalizeBaseUnit(current.baseUnit);
    if (!_valid(previousSize) ||
        !_valid(currentSize) ||
        previousBaseUnit.isEmpty ||
        previousBaseUnit != currentBaseUnit ||
        currentSize >= previousSize ||
        current.price < previous.price ||
        !_valid(previous.price) ||
        !_valid(current.price)) {
      return null;
    }

    final previousUnitPrice = previous.price / previousSize;
    final currentUnitPrice = current.price / currentSize;
    if (!_valid(previousUnitPrice) || !_valid(currentUnitPrice)) {
      return null;
    }

    final sizeDropPercent = ((previousSize - currentSize) / previousSize) * 100;
    final unitPriceIncreasePercent =
        ((currentUnitPrice - previousUnitPrice) / previousUnitPrice) * 100;
    final summary =
        'Size decreased ${sizeDropPercent.toStringAsFixed(1)}%, '
        'unit price up ${unitPriceIncreasePercent.toStringAsFixed(1)}%';

    return ShrinkflationAlert(
      previous: previous,
      current: current,
      sizeDropPercent: sizeDropPercent,
      unitPriceIncreasePercent: unitPriceIncreasePercent,
      summaryMessage: summary,
    );
  }

  String _entryKey(PriceReport entry) {
    if (entry.productId > 0) {
      return 'id:${entry.productId}';
    }
    final name = (entry.name ?? '').trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    final brand = (entry.brand ?? '').trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    return 'name:$name|brand:$brand';
  }

  DateTime _recordedAt(PriceReport entry) {
    return entry.recordedAt;
  }

  bool _valid(double value) => value.isFinite && value > 0;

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
}

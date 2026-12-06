import '../../../../core/utils/database_value_parser.dart';

class Store {
  final int id;
  final String name;
  final String? branch;
  final String? location;
  final String ownerId;
  final DateTime createdAt;

  const Store({
    required this.id,
    required this.name,
    this.branch,
    this.location,
    required this.ownerId,
    required this.createdAt,
  });

  factory Store.fromMap(Map<String, dynamic> map) {
    final createdAt =
        DatabaseValueParser.dateTime(map['created_at']) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    return Store(
      id: DatabaseValueParser.integer(map['id']) ?? 0,
      name: DatabaseValueParser.string(map['name']) ?? 'Unnamed Store',
      branch:
          DatabaseValueParser.string(map['branch']) ??
          DatabaseValueParser.string(map['branch_name']),
      location:
          DatabaseValueParser.string(map['location']) ??
          DatabaseValueParser.string(map['address']),
      ownerId: DatabaseValueParser.string(map['owner_id']) ?? '',
      createdAt: createdAt,
    );
  }
}

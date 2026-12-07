import '../../../../core/utils/database_value_parser.dart';

class Store {
  final int id;
  final String name;
  final String ownerId;
  final DateTime createdAt;
  final String? emoji;

  const Store({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.createdAt,
    this.emoji,
  });

  String get displayEmoji {
    final value = emoji?.trim();
    return value == null || value.isEmpty ? '🏪' : value;
  }

  factory Store.fromMap(Map<String, dynamic> map) {
    final createdAt =
        DatabaseValueParser.dateTime(map['created_at']) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    return Store(
      id: DatabaseValueParser.integer(map['id']) ?? 0,
      name: DatabaseValueParser.string(map['name']) ?? 'Unnamed Store',
      ownerId: DatabaseValueParser.string(map['owner_id']) ?? '',
      createdAt: createdAt,
      emoji: DatabaseValueParser.string(map['emoji']),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'owner_id': ownerId,
    'created_at': createdAt.toIso8601String(),
    'emoji': emoji,
  };

  Store copyWith({
    int? id,
    String? name,
    String? ownerId,
    DateTime? createdAt,
    String? emoji,
    bool clearEmoji = false,
  }) => Store(
    id: id ?? this.id,
    name: name ?? this.name,
    ownerId: ownerId ?? this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    emoji: clearEmoji ? null : emoji ?? this.emoji,
  );
}

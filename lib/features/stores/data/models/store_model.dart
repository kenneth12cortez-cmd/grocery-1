class Store {
  final int id;
  final String name;
  final String ownerId;
  final DateTime createdAt;

  const Store({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.createdAt,
  });

  factory Store.fromMap(Map<String, dynamic> map) {
    return Store(
      id: (map['id'] as num).toInt(),
      name: map['name'] as String,
      ownerId: map['owner_id'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

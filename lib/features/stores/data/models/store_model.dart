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
        DateTime.tryParse(map['created_at'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    return Store(
      id: (map['id'] as num?)?.toInt() ?? 0,
      name: (map['name'] as String?) ?? 'Unnamed Store',
      branch: map['branch'] as String? ?? map['branch_name'] as String?,
      location: map['location'] as String? ?? map['address'] as String?,
      ownerId: (map['owner_id'] as String?) ?? '',
      createdAt: createdAt,
    );
  }
}

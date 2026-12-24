class FamilySpace {
  const FamilySpace({
    required this.id,
    required this.name,
    this.createById,
    this.createdAt,
    this.isLeader = false,
  });

  final String id;
  final String name;
  final int? createById;
  final DateTime? createdAt;
  final bool isLeader;

  FamilySpace copyWith({
    String? id,
    String? name,
    int? createById,
    DateTime? createdAt,
    bool? isLeader,
  }) {
    return FamilySpace(
      id: id ?? this.id,
      name: name ?? this.name,
      createById: createById ?? this.createById,
      createdAt: createdAt ?? this.createdAt,
      isLeader: isLeader ?? this.isLeader,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FamilySpace &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

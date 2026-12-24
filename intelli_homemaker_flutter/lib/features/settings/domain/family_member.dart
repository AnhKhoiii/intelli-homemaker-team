class FamilyMember {
  const FamilyMember({
    required this.id,
    required this.name,
    required this.avatarText,
    required this.familyRole,
    required this.systemRole,
    this.isCurrentUser = false,
  });

  final String id;
  final String name;
  final String avatarText;
  final String familyRole;
  final String systemRole;
  final bool isCurrentUser;

  FamilyMember copyWith({
    String? id,
    String? name,
    String? avatarText,
    String? familyRole,
    String? systemRole,
    bool? isCurrentUser,
  }) {
    return FamilyMember(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarText: avatarText ?? this.avatarText,
      familyRole: familyRole ?? this.familyRole,
      systemRole: systemRole ?? this.systemRole,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FamilyMember &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

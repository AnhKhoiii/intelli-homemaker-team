class Profile {
  const Profile({
    required this.name,
    required this.avatarText,
    required this.familyRole,
    required this.systemRole,
  });

  final String name;
  final String avatarText;
  final String familyRole;
  final String systemRole;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Profile &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          avatarText == other.avatarText &&
          familyRole == other.familyRole &&
          systemRole == other.systemRole;

  @override
  int get hashCode => Object.hash(name, avatarText, familyRole, systemRole);
}

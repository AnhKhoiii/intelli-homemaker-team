class FamilyMemberDraft {
  const FamilyMemberDraft({
    required this.username,
    required this.familyRole,
    required this.systemRole,
  });

  final String username;
  final String familyRole;
  final String systemRole;

  void validate() {
    if (username.trim().isEmpty) {
      throw ArgumentError('Username must not be empty');
    }
  }

  FamilyMemberDraft normalized() {
    validate();
    return FamilyMemberDraft(
      username: username.trim(),
      familyRole: familyRole.trim(),
      systemRole: systemRole.trim(),
    );
  }
}

class TaskAssignee {
  const TaskAssignee({
    required this.id,
    required this.name,
    required this.avatarText,
  });

  final String id;
  final String name;
  final String avatarText;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskAssignee &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

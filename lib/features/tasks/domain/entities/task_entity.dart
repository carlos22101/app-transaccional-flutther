class TaskEntity {
  final int id;
  final int userId;
  final String title;
  final String description;
  final bool done;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TaskEntity({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.done,
    required this.createdAt,
    required this.updatedAt,
  });

  TaskEntity copyWith({String? title, String? description, bool? done}) => TaskEntity(
    id: id,
    userId: userId,
    title: title ?? this.title,
    description: description ?? this.description,
    done: done ?? this.done,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
  );
}

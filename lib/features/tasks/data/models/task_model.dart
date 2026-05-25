import '../../domain/entities/task_entity.dart';

class TaskModel {
  final int id;
  final int userId;
  final String title;
  final String description;
  final bool done;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.done,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
    id: json['id'] as int,
    userId: json['user_id'] as int,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    done: json['done'] as bool,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  TaskEntity toEntity() => TaskEntity(
    id: id,
    userId: userId,
    title: title,
    description: description,
    done: done,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

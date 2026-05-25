import '../entities/task_entity.dart';

abstract class TaskRepository {
  Future<List<TaskEntity>> getTasks();
  Future<TaskEntity> createTask(String title, String description);
  Future<TaskEntity> updateTask(int id, {String? title, String? description, bool? done});
  Future<void> deleteTask(int id);
}

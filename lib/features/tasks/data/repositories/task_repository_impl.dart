import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_remote_datasource.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource dataSource;

  TaskRepositoryImpl(this.dataSource);

  @override
  Future<List<TaskEntity>> getTasks() async {
    final models = await dataSource.getTasks();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<TaskEntity> createTask(String title, String description) async {
    final model = await dataSource.createTask(title, description);
    return model.toEntity();
  }

  @override
  Future<TaskEntity> updateTask(int id, {String? title, String? description, bool? done}) async {
    final data = <String, dynamic>{};
    if (title != null) data['title'] = title;
    if (description != null) data['description'] = description;
    if (done != null) data['done'] = done;
    final model = await dataSource.updateTask(id, data);
    return model.toEntity();
  }

  @override
  Future<void> deleteTask(int id) => dataSource.deleteTask(id);
}

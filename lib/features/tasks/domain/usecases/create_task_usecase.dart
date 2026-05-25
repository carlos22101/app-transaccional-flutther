import '../../../../core/usecases/usecase.dart';
import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class CreateTaskParams {
  final String title;
  final String description;
  const CreateTaskParams({required this.title, required this.description});
}

class CreateTaskUseCase implements UseCase<TaskEntity, CreateTaskParams> {
  final TaskRepository repository;
  CreateTaskUseCase(this.repository);

  @override
  Future<TaskEntity> call(CreateTaskParams params) =>
      repository.createTask(params.title, params.description);
}

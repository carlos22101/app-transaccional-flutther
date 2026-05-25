import '../../../../core/usecases/usecase.dart';
import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class UpdateTaskParams {
  final int id;
  final String? title;
  final String? description;
  final bool? done;
  const UpdateTaskParams({required this.id, this.title, this.description, this.done});
}

class UpdateTaskUseCase implements UseCase<TaskEntity, UpdateTaskParams> {
  final TaskRepository repository;
  UpdateTaskUseCase(this.repository);

  @override
  Future<TaskEntity> call(UpdateTaskParams params) => repository.updateTask(
    params.id,
    title: params.title,
    description: params.description,
    done: params.done,
  );
}

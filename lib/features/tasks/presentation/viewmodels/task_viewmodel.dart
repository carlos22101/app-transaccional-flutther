import 'package:flutter/foundation.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import '../../domain/usecases/create_task_usecase.dart';
import '../../domain/usecases/update_task_usecase.dart';
import '../../domain/usecases/delete_task_usecase.dart';

enum TaskStatus { idle, loading, success, error }

class TaskViewModel extends ChangeNotifier {
  final GetTasksUseCase _getTasksUseCase;
  final CreateTaskUseCase _createTaskUseCase;
  final UpdateTaskUseCase _updateTaskUseCase;
  final DeleteTaskUseCase _deleteTaskUseCase;

  List<TaskEntity> _tasks = [];
  TaskStatus _status = TaskStatus.idle;
  String _errorMessage = '';

  TaskViewModel(
    this._getTasksUseCase,
    this._createTaskUseCase,
    this._updateTaskUseCase,
    this._deleteTaskUseCase,
  );

  List<TaskEntity> get tasks => _tasks;
  List<TaskEntity> get pendingTasks => _tasks.where((t) => !t.done).toList();
  List<TaskEntity> get completedTasks => _tasks.where((t) => t.done).toList();
  TaskStatus get status => _status;
  String get errorMessage => _errorMessage;

  Future<void> loadTasks() async {
    _status = TaskStatus.loading;
    notifyListeners();
    try {
      _tasks = await _getTasksUseCase(const NoParams());
      _status = TaskStatus.success;
    } catch (e) {
      _status = TaskStatus.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<bool> createTask(String title, String description) async {
    try {
      final task = await _createTaskUseCase(
        CreateTaskParams(title: title, description: description),
      );
      _tasks.insert(0, task);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleDone(TaskEntity task) async {
    try {
      final updated = await _updateTaskUseCase(
        UpdateTaskParams(id: task.id, done: !task.done),
      );
      final idx = _tasks.indexWhere((t) => t.id == task.id);
      if (idx != -1) _tasks[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateTask(int id, String title, String description) async {
    try {
      final updated = await _updateTaskUseCase(
        UpdateTaskParams(id: id, title: title, description: description),
      );
      final idx = _tasks.indexWhere((t) => t.id == id);
      if (idx != -1) _tasks[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTask(int id) async {
    try {
      await _deleteTaskUseCase(DeleteTaskParams(id: id));
      _tasks.removeWhere((t) => t.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  void reset() {
    _tasks = [];
    _status = TaskStatus.idle;
    notifyListeners();
  }
}

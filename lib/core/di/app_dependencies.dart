import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../features/tasks/data/datasources/task_remote_datasource.dart';
import '../../features/tasks/data/repositories/task_repository_impl.dart';
import '../../features/tasks/domain/usecases/create_task_usecase.dart';
import '../../features/tasks/domain/usecases/delete_task_usecase.dart';
import '../../features/tasks/domain/usecases/get_tasks_usecase.dart';
import '../../features/tasks/domain/usecases/update_task_usecase.dart';
import '../../features/tasks/presentation/viewmodels/task_viewmodel.dart';

class AppDependencies {
  static late SharedPreferences _prefs;
  static late http.Client _httpClient;

  static late AuthViewModel authViewModel;
  static late TaskViewModel taskViewModel;

  static Future<void> init() async {
    // Infraestructura
    _prefs = await SharedPreferences.getInstance();
    _httpClient = http.Client();

    // Feature auth
    final authDataSource = AuthRemoteDataSource(_httpClient);
    final authRepo = AuthRepositoryImpl(authDataSource, _prefs);
    final loginUseCase = LoginUseCase(authRepo);
    final registerUseCase = RegisterUseCase(authRepo);
    final logoutUseCase = LogoutUseCase(authRepo);
    authViewModel = AuthViewModel(loginUseCase, registerUseCase, logoutUseCase, authRepo);

    // Feature tasks
    final taskDataSource = TaskRemoteDataSource(_httpClient, _prefs);
    final taskRepo = TaskRepositoryImpl(taskDataSource);
    final getTasksUseCase = GetTasksUseCase(taskRepo);
    final createTaskUseCase = CreateTaskUseCase(taskRepo);
    final updateTaskUseCase = UpdateTaskUseCase(taskRepo);
    final deleteTaskUseCase = DeleteTaskUseCase(taskRepo);
    taskViewModel = TaskViewModel(getTasksUseCase, createTaskUseCase, updateTaskUseCase, deleteTaskUseCase);
  }
}

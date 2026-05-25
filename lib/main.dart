import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'core/di/app_dependencies.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/tasks/presentation/screens/tasks_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  await AppDependencies.init();
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: AppDependencies.authViewModel),
        ChangeNotifierProvider.value(value: AppDependencies.taskViewModel),
      ],
      child: MaterialApp(
        title: 'Todo App',
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        initialRoute: AppDependencies.authViewModel.isLoggedIn ? '/tasks' : '/login',
        routes: {
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/tasks': (_) => const TasksScreen(),
        },
      ),
    );
  }
}

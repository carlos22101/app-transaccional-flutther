import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import '../widgets/task_card.dart';
import '../widgets/task_form_sheet.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  bool _pendingExpanded = true;
  bool _completedExpanded = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskViewModel>().loadTasks();
    });
  }

  String _todayLabel() {
    final now = DateTime.now();
    const months = [
      'enero','febrero','marzo','abril','mayo','junio',
      'julio','agosto','septiembre','octubre','noviembre','diciembre'
    ];
    const days = ['lunes','martes','miércoles','jueves','viernes','sábado','domingo'];
    final weekday = days[now.weekday - 1];
    final cap = weekday[0].toUpperCase() + weekday.substring(1);
    return '$cap, ${now.day} de ${months[now.month - 1]}';
  }

  void _showCreateSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const TaskFormSheet(),
    );
  }

  Future<void> _logout() async {
    await context.read<AuthViewModel>().logout();
    context.read<TaskViewModel>().reset();
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FB),
      body: SafeArea(
        child: Consumer<TaskViewModel>(
          builder: (context, vm, _) {
            return CustomScrollView(
              slivers: [
                // AppBar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 16, 0),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.check_rounded, color: cs.onPrimary, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Text('Markd',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            )),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.logout_rounded, color: Colors.black54),
                          onPressed: _logout,
                        ),
                      ],
                    ),
                  ),
                ),

                // Título y fecha
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mis Tareas',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            )),
                        const SizedBox(height: 2),
                        Text(_todayLabel(),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.black38,
                            )),
                      ],
                    ),
                  ),
                ),

                if (vm.status == TaskStatus.loading && vm.tasks.isEmpty)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (vm.status == TaskStatus.error)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.error_outline, size: 48, color: cs.error),
                          const SizedBox(height: 8),
                          Text(vm.errorMessage, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          FilledButton(
                              onPressed: vm.loadTasks,
                              child: const Text('Reintentar')),
                        ],
                      ),
                    ),
                  )
                else if (vm.tasks.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72, height: 72,
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.check_rounded,
                                size: 36, color: cs.primary),
                          ),
                          const SizedBox(height: 16),
                          Text('Sin tareas pendientes',
                              style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text('Toca + Nueva tarea para comenzar',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.black38)),
                        ],
                      ),
                    ),
                  )
                else ...[
                  // Sección Pendientes
                  if (vm.pendingTasks.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: GestureDetector(
                        onTap: () => setState(
                            () => _pendingExpanded = !_pendingExpanded),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                          child: Row(
                            children: [
                              Text('Pendientes',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  )),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: cs.primary,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('${vm.pendingTasks.length}',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold)),
                              ),
                              const Spacer(),
                              Icon(
                                _pendingExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: Colors.black38,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_pendingExpanded)
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => TaskCard(task: vm.pendingTasks[i]),
                          childCount: vm.pendingTasks.length,
                        ),
                      ),
                  ],

                  // Sección Completadas
                  if (vm.completedTasks.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: GestureDetector(
                        onTap: () => setState(
                            () => _completedExpanded = !_completedExpanded),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                          child: Row(
                            children: [
                              Text('Completadas',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  )),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade400,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('${vm.completedTasks.length}',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold)),
                              ),
                              const Spacer(),
                              Icon(
                                _completedExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: Colors.black38,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_completedExpanded)
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => TaskCard(task: vm.completedTasks[i]),
                          childCount: vm.completedTasks.length,
                        ),
                      ),
                  ],

                  const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
                ],
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateSheet,
        backgroundColor: cs.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
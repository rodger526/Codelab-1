import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/user_preferences.dart';
import 'task_form_screen.dart';
import 'task_search_controls.dart';
import 'tasks_view_model.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  late final UserPreferences _preferences;
  late Future<String> _nameFuture;

  @override
  void initState() {
    super.initState();

    _preferences = UserPreferences(SharedPreferencesAsync());
    _nameFuture = _preferences.readName();
  }

  Future<void> _openSettings() async {
    await context.push('/settings');

    if (!mounted) return;

    setState(() {
      _nameFuture = _preferences.readName();
    });
  }

  Widget _buildGreeting() {
    return FutureBuilder<String>(
      future: _nameFuture,
      builder: (context, snapshot) {
        final name = snapshot.data ?? 'rodger';

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¡Hola, $name!',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Bienvenido de nuevo. Estas son tus tareas.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();

    final busy = viewModel.isLoading || viewModel.isSaving;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis tareas'),
        actions: [
          IconButton(
            tooltip: 'Actualizar tareas',
            onPressed: busy ? null : () => viewModel.loadTasks(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Configuración',
            onPressed: _openSettings,
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nueva tarea',
        onPressed: busy
            ? null
            : () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TaskFormScreen(),
                  ),
                );
              },
        child: const Icon(Icons.add),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildGreeting(),
          Expanded(child: _buildBody(context, viewModel)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, TasksViewModel viewModel) {
    // CARGA
    if (viewModel.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Cargando tus tareas...'),
          ],
        ),
      );
    }

    // ERROR
    if (viewModel.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 64),
              const SizedBox(height: 16),
              Text(
                viewModel.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: viewModel.isSaving
                    ? null
                    : () => viewModel.loadTasks(),
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    // LISTA ORIGINAL VACÍA
    if (viewModel.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 64),
            const SizedBox(height: 16),
            const Text('Todavía no hay tareas para mostrar.'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: viewModel.isSaving
                  ? null
                  : () => viewModel.loadTasks(),
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar'),
            ),
          ],
        ),
      );
    }

    // RESULTADOS FILTRADOS
    return Column(
      children: [
        const TaskSearchControls(),
        if (viewModel.visibleTasks.isEmpty)
          const Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No hay resultados para estos filtros.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: viewModel.loadTasks,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                itemCount: viewModel.visibleTasks.length,
                itemBuilder: (context, index) {
                  final task = viewModel.visibleTasks[index];

                  return Card(
                    child: ListTile(
                      leading: Semantics(
                        label: task.isCompleted
                            ? 'Tarea completada'
                            : 'Tarea pendiente',
                        child: Icon(
                          task.isCompleted
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                        ),
                      ),
                      title: Text(task.title),
                      subtitle: Text('Prioridad: ${task.priority}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/task/${task.id}'),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

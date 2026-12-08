import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../domain/task.dart';
import 'tasks_view_model.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.task});

  final Task? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  String _priority = 'Media';
  bool _completed = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.task?.title ?? '');

    _descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );

    final priority = widget.task?.priority;

    if (['Alta', 'Media', 'Baja'].contains(priority)) {
      _priority = priority!;
    }

    _completed = widget.task?.isCompleted ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    final viewModel = context.read<TasksViewModel>();

    if (viewModel.isSaving) return;

    final task = Task(
      id: widget.task?.id ?? 0,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _priority,
      isCompleted: _completed,
      userId: widget.task?.userId ?? 2,
    );

    final success = _isEditing
        ? await viewModel.updateTask(task)
        : await viewModel.createTask(task);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Tarea actualizada correctamente.'
                : 'Tarea creada correctamente.',
          ),
        ),
      );

      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            viewModel.saveErrorMessage ?? 'No se pudo guardar la tarea.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();

    final busy = viewModel.isSaving || viewModel.isLoading;

    return PopScope(
      canPop: !viewModel.isSaving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Editar tarea' : 'Nueva tarea'),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TextFormField(
                controller: _titleController,
                enabled: !busy,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa el título de la tarea.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                enabled: !busy,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa una descripción.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _priority,
                decoration: const InputDecoration(
                  labelText: 'Prioridad',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Alta', child: Text('Alta')),
                  DropdownMenuItem(value: 'Media', child: Text('Media')),
                  DropdownMenuItem(value: 'Baja', child: Text('Baja')),
                ],
                onChanged: busy
                    ? null
                    : (value) {
                        if (value == null) return;

                        setState(() {
                          _priority = value;
                        });
                      },
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Tarea completada'),
                value: _completed,
                onChanged: busy
                    ? null
                    : (value) {
                        setState(() {
                          _completed = value;
                        });
                      },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: busy ? null : _saveTask,
                child: viewModel.isSaving
                    ? const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 12),
                          Text('Guardando...'),
                        ],
                      )
                    : const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

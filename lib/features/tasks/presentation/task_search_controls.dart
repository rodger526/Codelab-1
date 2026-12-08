import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';

class TaskSearchControls extends StatefulWidget {
  const TaskSearchControls({super.key});

  @override
  State<TaskSearchControls> createState() => _TaskSearchControlsState();
}

class _TaskSearchControlsState extends State<TaskSearchControls> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();

    _search = TextEditingController(text: context.read<TasksViewModel>().query);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TasksViewModel>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _search,
            decoration: const InputDecoration(
              labelText: 'Buscar por título',
              hintText: 'Escribe el nombre de una tarea',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: context.read<TasksViewModel>().setQuery,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Solo pendientes'),
            subtitle: const Text('Ocultar las tareas completadas'),
            value: model.onlyPending,
            onChanged: context.read<TasksViewModel>().setOnlyPending,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                _search.clear();
                context.read<TasksViewModel>().clearFilters();
              },
              icon: const Icon(Icons.filter_alt_off),
              label: const Text('Limpiar filtros'),
            ),
          ),
        ],
      ),
    );
  }
}

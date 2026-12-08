import 'package:flutter/foundation.dart';

import '../../../core/task_failure.dart';
import '../data/task_repository.dart';
import '../domain/task.dart';

class TasksViewModel extends ChangeNotifier {
  TasksViewModel(this._repository);

  final TaskRepository _repository;

  List<Task> _tasks = [];

  bool isLoading = false;
  bool isSaving = false;

  String? errorMessage;
  String? saveErrorMessage;

  // ESTADO DE BÚSQUEDA Y FILTROS
  String query = '';
  bool onlyPending = false;

  // LISTA ORIGINAL
  List<Task> get tasks => List.unmodifiable(_tasks);

  // LISTA FILTRADA, SIN MODIFICAR LA ORIGINAL
  List<Task> get visibleTasks {
    final normalizedQuery = query.trim().toLowerCase();

    return _tasks.where((task) {
      final matchesText = task.title.toLowerCase().contains(normalizedQuery);

      final matchesState = !onlyPending || !task.isCompleted;

      return matchesText && matchesState;
    }).toList();
  }

  bool get isEmpty => !isLoading && errorMessage == null && _tasks.isEmpty;

  // ACTUALIZAR BÚSQUEDA
  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  // ACTIVAR O DESACTIVAR FILTRO DE PENDIENTES
  void setOnlyPending(bool value) {
    onlyPending = value;
    notifyListeners();
  }

  // LIMPIAR TODOS LOS FILTROS
  void clearFilters() {
    query = '';
    onlyPending = false;
    notifyListeners();
  }

  // CARGAR TAREAS
  Future<void> loadTasks() async {
    if (isLoading || isSaving) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _repository.getTasks();
    } on TaskFailure catch (failure) {
      _tasks = [];
      errorMessage = failure.message;
    } catch (error) {
      _tasks = [];
      errorMessage = 'Ocurrió un problema inesperado.';
      debugPrint('Error inesperado: $error');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // BUSCAR TAREA POR ID
  Task? findTask(int? id) {
    if (id == null) return null;

    for (final task in _tasks) {
      if (task.id == id) return task;
    }

    return null;
  }

  // CONTROLAR ENVÍOS REPETIDOS
  Future<bool> executeSave(Future<void> Function() operation) async {
    if (isSaving || isLoading) return false;

    isSaving = true;
    saveErrorMessage = null;
    notifyListeners();

    try {
      await operation();

      return true;
    } on TaskFailure catch (failure) {
      saveErrorMessage = failure.message;

      return false;
    } catch (error) {
      saveErrorMessage = 'No se pudo completar la operación.';

      debugPrint('Error al guardar: $error');

      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  // CREAR TAREA
  Future<bool> createTask(Task task) {
    return executeSave(() async {
      final created = await _repository.createTask(task);

      _tasks = [..._tasks, created];
    });
  }

  // EDITAR TAREA
  Future<bool> updateTask(Task task) {
    return executeSave(() async {
      await _repository.save(task);

      _tasks = [
        for (final item in _tasks)
          if (item.id == task.id) task else item,
      ];
    });
  }

  // ELIMINAR TAREA
  Future<bool> deleteTask(int id) {
    return executeSave(() async {
      await _repository.deleteTask(id);

      _tasks = _tasks.where((task) => task.id != id).toList();
    });
  }

  // CAMBIAR ESTADO
  Future<bool> toggleCompleted(int id) async {
    final current = findTask(id);

    if (current == null) return false;

    final updated = current.copyWith(isCompleted: !current.isCompleted);

    return updateTask(updated);
  }
}

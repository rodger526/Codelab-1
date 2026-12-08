import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/task_failure.dart';
import '../domain/task.dart';
import 'task_api_service.dart';
import 'task_repository.dart';

class RemoteTaskRepository implements TaskRepository {
  RemoteTaskRepository(this._apiService);

  final TaskApiService _apiService;

  List<Task> _tasks = [];

  // TRADUCIR ERRORES
  Future<T> _execute<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on DioException catch (error) {
      debugPrint('Error HTTP: $error');

      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        throw const TaskFailure('El servidor tardó demasiado.');
      }

      final statusCode = error.response?.statusCode;

      if (statusCode != null) {
        throw TaskFailure('La API respondió con HTTP $statusCode.');
      }

      if (error.error is FormatException) {
        throw const TaskFailure('La API devolvió datos inesperados.');
      }

      throw const TaskFailure('Revisa tu conexión a internet.');
    } on FormatException catch (error) {
      debugPrint('Error de formato: $error');

      throw const TaskFailure('La API devolvió datos inesperados.');
    } on TypeError catch (error) {
      debugPrint('Error de tipo: $error');

      throw const TaskFailure('La API devolvió datos inesperados.');
    }
  }

  // CONSULTAR
  @override
  Future<List<Task>> getTasks() {
    return _execute(() async {
      _tasks = await _apiService.getTasks();

      return List.unmodifiable(_tasks);
    });
  }

  // CREAR
  @override
  Future<Task> createTask(Task task) {
    return _execute(() async {
      var created = await _apiService.createTask(task);

      // JSONPlaceholder puede repetir el ID de creación.
      if (_tasks.any((item) => item.id == created.id)) {
        final nextId =
            _tasks.fold<int>(
              created.id,
              (maxId, item) => item.id > maxId ? item.id : maxId,
            ) +
            1;

        created = created.copyWith(id: nextId);
      }

      _tasks = [..._tasks, created];

      return created;
    });
  }

  // EDITAR
  @override
  Future<void> save(Task task) {
    return _execute(() async {
      await _apiService.updateTask(task);

      final index = _tasks.indexWhere((item) => item.id == task.id);

      if (index != -1) {
        _tasks[index] = task;
      }
    });
  }

  // ELIMINAR
  @override
  Future<void> deleteTask(int id) {
    return _execute(() async {
      await _apiService.deleteTask(id);

      _tasks.removeWhere((task) => task.id == id);
    });
  }
}

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../domain/task.dart';

class TaskApiService {
  static const int userId = 2;

  TaskApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'https://jsonplaceholder.typicode.com',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
        ),
      );

  final Dio _dio;

  // GET: CONSULTAR TAREAS
  Future<List<Task>> getTasks() async {
    final response = await _dio.get<List<dynamic>>(
      '/todos',
      queryParameters: {'userId': userId},
    );

    debugPrint('GET /todos?userId=$userId -> HTTP ${response.statusCode}');

    final rows = response.data;

    if (rows == null) {
      throw const FormatException('La respuesta no contiene una lista.');
    }

    return rows.map((row) {
      final json = Map<String, dynamic>.from(row as Map);
      return Task.fromJson(json);
    }).toList();
  }

  // POST: CREAR TAREA
  Future<Task> createTask(Task task) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/todos',
      data: task.toJson(),
    );

    debugPrint('POST /todos -> HTTP ${response.statusCode}');

    final data = response.data;

    if (data == null) {
      throw const FormatException('La API no devolvió la tarea creada.');
    }

    return task.copyWith(id: data['id'] as int);
  }

  // PUT: ACTUALIZAR TAREA
  Future<void> updateTask(Task task) async {
    final response = await _dio.put('/todos/${task.id}', data: task.toJson());

    debugPrint('PUT /todos/${task.id} -> HTTP ${response.statusCode}');
  }

  // DELETE: ELIMINAR TAREA
  Future<void> deleteTask(int id) async {
    final response = await _dio.delete('/todos/$id');

    debugPrint('DELETE /todos/$id -> HTTP ${response.statusCode}');
  }
}

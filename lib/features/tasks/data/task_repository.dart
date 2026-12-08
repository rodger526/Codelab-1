import '../domain/task.dart';

abstract class TaskRepository {
  Future<List<Task>> getTasks();

  Future<Task> createTask(Task task);

  Future<void> save(Task task);

  Future<void> deleteTask(int id);
}

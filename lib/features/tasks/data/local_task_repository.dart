import '../domain/task.dart';
import 'task_repository.dart';

class LocalTaskRepository implements TaskRepository {
  final List<Task> _tasks = [
    const Task(
      id: 1,
      title: 'Completar proyecto de Flutter',
      description:
          'Desarrollar el modelo de datos Task y comprobar '
          'la navegación entre las pantallas de TaskFlow.',
      priority: 'Alta',
      isCompleted: false,
      userId: 1,
    ),
    const Task(
      id: 2,
      title: 'Estudiar programación Dart',
      description:
          'Repasar clases, constructores, tipos de datos '
          'y conversión de información JSON.',
      priority: 'Alta',
      isCompleted: false,
      userId: 1,
    ),
    const Task(
      id: 3,
      title: 'Preparar exposición académica',
      description:
          'Organizar las diapositivas y practicar '
          'la presentación del trabajo.',
      priority: 'Media',
      isCompleted: true,
      userId: 1,
    ),
    const Task(
      id: 4,
      title: 'Organizar entregas semanales',
      description:
          'Revisar las fechas de entrega de las materias '
          'y establecer prioridades.',
      priority: 'Media',
      isCompleted: false,
      userId: 1,
    ),
    const Task(
      id: 5,
      title: 'Verificar funcionamiento de TaskFlow',
      description:
          'Ejecutar flutter analyze, comprobar las pantallas '
          'y tomar capturas como evidencia.',
      priority: 'Baja',
      isCompleted: false,
      userId: 1,
    ),
  ];

  @override
  Future<List<Task>> getTasks() async {
    return List.unmodifiable(_tasks);
  }

  @override
  Future<Task> createTask(Task task) async {
    final nextId =
        _tasks.fold<int>(
          0,
          (maxId, item) => item.id > maxId ? item.id : maxId,
        ) +
        1;

    final created = task.copyWith(id: nextId);

    _tasks.add(created);

    return created;
  }

  @override
  Future<void> save(Task task) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);

    if (index == -1) return;

    _tasks[index] = task;
  }

  @override
  Future<void> deleteTask(int id) async {
    _tasks.removeWhere((task) => task.id == id);
  }
}

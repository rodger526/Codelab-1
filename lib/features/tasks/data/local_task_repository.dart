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
  Future<List<Task>> getTasks() async => List.unmodifiable(_tasks);

  @override
  void save(Task task) {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) return;
    _tasks[index] = task;
  }
}

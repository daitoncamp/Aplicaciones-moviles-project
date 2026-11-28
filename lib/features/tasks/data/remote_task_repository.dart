import '../domain/task.dart';
import 'task_api_service.dart';
import 'task_repository.dart';

class RemoteTaskRepository implements TaskRepository {
  RemoteTaskRepository(this._apiService);

  final TaskApiService _apiService;
  List<Task> _tasks = [];

  @override
  Future<List<Task>> getTasks() async {
    _tasks = await _apiService.getTasks();
    return List.unmodifiable(_tasks);
  }

  @override
  void save(Task task) {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) return;
    _tasks[index] = task;
  }

  // JSONPlaceholder simula las escrituras: no guarda las tareas creadas.
  // Por eso se recuerdan aquí y no se envían PATCH/DELETE de algo que el
  // servidor nunca almacenó.
  final Set<int> _createdIds = {};

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    final response = await _apiService.createTask(title);

    // La API de práctica responde siempre con el mismo id (201); si ya existe
    // en la lista, se usa el siguiente libre para no duplicar ids.
    final usedIds = _tasks.map((task) => task.id).toSet();
    var id = response.id;
    if (usedIds.contains(id)) {
      id = usedIds.isEmpty ? 1 : usedIds.reduce((a, b) => a > b ? a : b) + 1;
    }

    final task = Task(
      id: id,
      title: title,
      description: description,
      priority: priority,
      isCompleted: false,
      userId: response.userId,
    );
    _tasks = [..._tasks, task];
    _createdIds.add(id);
    return task;
  }

  @override
  Future<void> updateTask(Task task) async {
    if (!_createdIds.contains(task.id)) {
      await _apiService.updateTask(task);
    }
    save(task);
  }

  @override
  Future<void> deleteTask(int id) async {
    if (!_createdIds.contains(id)) {
      await _apiService.deleteTask(id);
    }
    _createdIds.remove(id);
    _tasks = _tasks.where((task) => task.id != id).toList();
  }
}

import 'dart:async';

import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

/// Tarea de ejemplo para las pruebas.
Task sampleTask({
  int id = 1,
  String title = 'Tarea de prueba',
  String priority = 'Media',
  bool isCompleted = false,
}) {
  return Task(
    id: id,
    title: title,
    description: 'Descripción de prueba',
    priority: priority,
    isCompleted: isCompleted,
    userId: 1,
  );
}

/// Repositorio en memoria: permite provocar éxito, vacío, error o espera
/// sin hacer ninguna petición de red.
class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository(this.items, {this.failure, this.gate});

  final List<Task> items;

  /// Si no es nulo, `getTasks` lanza este error.
  final TaskFailure? failure;

  /// Si no es nulo, `getTasks` espera hasta que se complete.
  final Completer<void>? gate;

  @override
  Future<List<Task>> getTasks() async {
    await gate?.future;
    if (failure != null) throw failure!;
    return List.of(items);
  }

  @override
  void save(Task task) {
    final index = items.indexWhere((item) => item.id == task.id);
    if (index >= 0) items[index] = task;
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    final task = Task(
      id: items.length + 1,
      title: title,
      description: description,
      priority: priority,
      isCompleted: false,
      userId: 1,
    );
    items.add(task);
    return task;
  }

  @override
  Future<void> updateTask(Task task) async => save(task);

  @override
  Future<void> deleteTask(int id) async {
    items.removeWhere((task) => task.id == id);
  }
}

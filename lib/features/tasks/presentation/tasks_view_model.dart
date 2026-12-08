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

  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isEmpty => !isLoading && errorMessage == null && _tasks.isEmpty;

  /// Texto de búsqueda y filtro de estado. Solo cambian qué se muestra:
  /// la lista original `_tasks` nunca se modifica.
  String query = '';
  bool onlyPending = false;

  List<Task> get visibleTasks {
    final text = query.trim().toLowerCase();
    return tasks.where((task) {
      final matchesText = task.title.toLowerCase().contains(text);
      final matchesState = !onlyPending || !task.isCompleted;
      return matchesText && matchesState;
    }).toList();
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void setOnlyPending(bool value) {
    onlyPending = value;
    notifyListeners();
  }

  void clearFilters() {
    query = '';
    onlyPending = false;
    notifyListeners();
  }

  Future<void> loadTasks() async {
    if (isLoading) return;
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

  Task? findTask(int? id) {
    if (id == null) return null;
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  void toggleCompleted(int id) {
    final current = findTask(id);
    if (current == null) return;
    final updated = current.copyWith(isCompleted: !current.isCompleted);
    _repository.save(updated);
    _tasks = [
      for (final task in _tasks)
        if (task.id == id) updated else task,
    ];
    notifyListeners();
  }

  /// Ejecuta una escritura una sola vez: mientras hay una en curso, otra
  /// solicitud se rechaza para no duplicar una creación o un borrado.
  Future<void> _runSaving(Future<void> Function() action) async {
    if (isSaving) {
      throw const TaskFailure(
        'Hay otra operación en curso. Espera un momento.',
      );
    }
    isSaving = true;
    notifyListeners();
    try {
      await action();
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<void> createTask(String title, String description, String priority) {
    return _runSaving(() async {
      final created = await _repository.createTask(
        title,
        description,
        priority,
      );
      _tasks = [..._tasks, created];
    });
  }

  Future<void> updateTask(Task task) {
    return _runSaving(() async {
      await _repository.updateTask(task);
      _tasks = [
        for (final item in _tasks)
          if (item.id == task.id) task else item,
      ];
    });
  }

  Future<void> deleteTask(int id) {
    return _runSaving(() async {
      await _repository.deleteTask(id);
      _tasks = _tasks.where((task) => task.id != id).toList();
    });
  }
}

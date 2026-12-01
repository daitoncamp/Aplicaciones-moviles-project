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

  @override
  Future<List<Task>> getTasks() async {
    return _guard(() async {
      _tasks = await _apiService.getTasks();
      return List.unmodifiable(_tasks);
    });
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
    final response = await _guard(() => _apiService.createTask(title));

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
      await _guard(() => _apiService.updateTask(task));
    }
    save(task);
  }

  @override
  Future<void> deleteTask(int id) async {
    if (!_createdIds.contains(id)) {
      await _guard(() => _apiService.deleteTask(id));
    }
    _createdIds.remove(id);
    _tasks = _tasks.where((task) => task.id != id).toList();
  }

  /// Traduce los errores técnicos a [TaskFailure]. El detalle técnico se deja
  /// en la consola; la vista solo recibe el mensaje comprensible.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      debugPrint('Error HTTP (${error.type}): ${error.message}');
      throw _failureFromDio(error);
    } on FormatException catch (error) {
      debugPrint('Datos inesperados: $error');
      throw const TaskFailure('La API devolvió datos inesperados.');
    } on TypeError catch (error) {
      debugPrint('Datos con tipos inesperados: $error');
      throw const TaskFailure('La API devolvió datos inesperados.');
    }
  }

  TaskFailure _failureFromDio(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return const TaskFailure('El servidor tardó demasiado.');
    }

    final status = error.response?.statusCode;
    if (status != null) {
      if (status == 404) {
        return const TaskFailure('No se encontró el recurso (HTTP 404).');
      }
      if (status >= 500) {
        return TaskFailure(
          'El servidor tuvo un problema (HTTP $status). Inténtalo de nuevo.',
        );
      }
      return TaskFailure('La API respondió con HTTP $status.');
    }

    return const TaskFailure('Revisa tu conexión a internet.');
  }
}

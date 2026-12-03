import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
    expect(model.isLoading, isFalse);
  });

  test('carga las tareas del repositorio', () async {
    final model = TasksViewModel(
      FakeTaskRepository([sampleTask(id: 1), sampleTask(id: 2)]),
    );

    await model.loadTasks();

    expect(model.tasks.length, 2);
    expect(model.isEmpty, isFalse);
    expect(model.errorMessage, isNull);
  });

  test('un fallo deja un mensaje comprensible y no una lista vacía', () async {
    final model = TasksViewModel(
      FakeTaskRepository(
        [],
        failure: const TaskFailure('Revisa tu conexión a internet.'),
      ),
    );

    await model.loadTasks();

    expect(model.errorMessage, 'Revisa tu conexión a internet.');
    expect(model.isEmpty, isFalse);
    expect(model.isLoading, isFalse);
    expect(model.tasks, isEmpty);
  });

  test('marcar como completada cambia el estado de la tarea', () async {
    final model = TasksViewModel(FakeTaskRepository([sampleTask(id: 5)]));
    await model.loadTasks();

    model.toggleCompleted(5);

    expect(model.findTask(5)!.isCompleted, isTrue);
  });

  test('crear, editar y eliminar actualizan la lista', () async {
    final model = TasksViewModel(FakeTaskRepository([sampleTask(id: 1)]));
    await model.loadTasks();

    await model.createTask('Nueva tarea', 'Descripción', 'Alta');
    expect(model.tasks.length, 2);
    final created = model.tasks.last;
    expect(created.title, 'Nueva tarea');
    expect(model.isSaving, isFalse);

    await model.updateTask(created.copyWith(title: 'Tarea editada'));
    expect(model.findTask(created.id)!.title, 'Tarea editada');

    await model.deleteTask(created.id);
    expect(model.findTask(created.id), isNull);
    expect(model.tasks.length, 1);
  });

  test('buscar un id inexistente devuelve null', () async {
    final model = TasksViewModel(FakeTaskRepository([sampleTask(id: 1)]));
    await model.loadTasks();

    expect(model.findTask(99), isNull);
    expect(model.findTask(null), isNull);
  });
}

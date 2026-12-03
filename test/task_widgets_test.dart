import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

Widget _listWith(TasksViewModel model) {
  return ChangeNotifierProvider<TasksViewModel>.value(
    value: model,
    child: const MaterialApp(home: TaskListScreen()),
  );
}

void main() {
  testWidgets('formulario pide un título', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TaskFormScreen()));

    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(find.text('Escribe un título para tu tarea.'), findsOneWidget);
  });

  testWidgets('formulario rechaza un título de dos caracteres', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TaskFormScreen()));

    await tester.enterText(find.byType(TextFormField).first, 'ab');
    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(
      find.text('El título necesita al menos 3 caracteres.'),
      findsOneWidget,
    );
  });

  testWidgets('lista muestra estado vacío', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();

    await tester.pumpWidget(_listWith(model));

    expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);
    expect(find.text('Actualizar'), findsOneWidget);
  });

  testWidgets('lista muestra el error con el botón Reintentar', (tester) async {
    final model = TasksViewModel(
      FakeTaskRepository(
        [],
        failure: const TaskFailure('Revisa tu conexión a internet.'),
      ),
    );
    await model.loadTasks();

    await tester.pumpWidget(_listWith(model));

    expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    expect(find.text('Todavía no hay tareas para mostrar.'), findsNothing);
  });

  testWidgets('lista muestra el indicador de carga y luego las tareas', (
    tester,
  ) async {
    final gate = Completer<void>();
    final model = TasksViewModel(
      FakeTaskRepository([sampleTask(title: 'Preparar demo')], gate: gate),
    );
    final loading = model.loadTasks();

    await tester.pumpWidget(_listWith(model));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    gate.complete();
    await loading;
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Preparar demo'), findsOneWidget);
  });
}

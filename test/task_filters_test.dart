import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

Future<TasksViewModel> _loadedModel() async {
  final model = TasksViewModel(
    FakeTaskRepository([
      sampleTask(id: 1, title: 'Preparar demo'),
      sampleTask(id: 2, title: 'Leer documentación', isCompleted: true),
      sampleTask(id: 3, title: 'Preparar informe', isCompleted: true),
    ]),
  );
  await model.loadTasks();
  return model;
}

Widget _listWith(TasksViewModel model) {
  return ChangeNotifierProvider<TasksViewModel>.value(
    value: model,
    child: const MaterialApp(home: TaskListScreen()),
  );
}

void main() {
  group('filtros del ViewModel', () {
    test('busca sin distinguir mayúsculas', () async {
      final model = await _loadedModel();

      model.setQuery('PREPARAR');

      expect(model.visibleTasks.map((task) => task.id), [1, 3]);
    });

    test('solo pendientes oculta las completadas', () async {
      final model = await _loadedModel();

      model.setOnlyPending(true);

      expect(model.visibleTasks.map((task) => task.id), [1]);
    });

    test('combina texto y solo pendientes', () async {
      final model = await _loadedModel();

      model.setQuery('preparar');
      model.setOnlyPending(true);

      expect(model.visibleTasks.map((task) => task.id), [1]);
    });

    test('sin coincidencias devuelve una lista vacía', () async {
      final model = await _loadedModel();

      model.setQuery('zzz');

      expect(model.visibleTasks, isEmpty);
    });

    test('limpiar recupera todas y no borra datos', () async {
      final model = await _loadedModel();
      model.setQuery('leer');
      model.setOnlyPending(true);

      model.clearFilters();

      expect(model.query, isEmpty);
      expect(model.onlyPending, isFalse);
      expect(model.visibleTasks.length, 3);
      expect(model.tasks.length, 3);
    });
  });

  group('búsqueda en la pantalla', () {
    testWidgets('buscar filtra la lista y Limpiar la recupera', (tester) async {
      final model = await _loadedModel();
      await tester.pumpWidget(_listWith(model));

      await tester.enterText(find.byType(TextField), 'LEER');
      await tester.pump();

      expect(find.text('Leer documentación'), findsOneWidget);
      expect(find.text('Preparar demo'), findsNothing);

      await tester.tap(find.text('Limpiar filtros'));
      await tester.pump();

      expect(find.text('Leer documentación'), findsOneWidget);
      expect(find.text('Preparar demo'), findsOneWidget);
      expect(find.text('Preparar informe'), findsOneWidget);
    });

    testWidgets('solo pendientes muestra únicamente las pendientes', (
      tester,
    ) async {
      final model = await _loadedModel();
      await tester.pumpWidget(_listWith(model));

      await tester.tap(find.text('Solo pendientes'));
      await tester.pump();

      expect(find.text('Preparar demo'), findsOneWidget);
      expect(find.text('Leer documentación'), findsNothing);
    });

    testWidgets('muestra el mensaje cuando no hay resultados', (tester) async {
      final model = await _loadedModel();
      await tester.pumpWidget(_listWith(model));

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();

      expect(
        find.text('No hay resultados para estos filtros.'),
        findsOneWidget,
      );
    });
  });
}

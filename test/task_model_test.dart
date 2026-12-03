import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

void main() {
  test('convierte completed y completa campos ausentes', () {
    final task = Task.fromJson({
      'id': 7,
      'title': 'Preparar demo',
      'completed': true,
      'userId': 1,
    });

    expect(task.id, 7);
    expect(task.isCompleted, isTrue);
    expect(task.description, 'Sin descripción (API)');
    expect(task.priority, 'Sin prioridad (API)');
  });

  test('reconoce el nombre local isCompleted y los seis campos', () {
    final task = Task.fromJson({
      'id': 3,
      'title': 'Tarea local',
      'description': 'Con descripción',
      'priority': 'Alta',
      'isCompleted': false,
      'userId': 2,
    });

    expect(task.description, 'Con descripción');
    expect(task.priority, 'Alta');
    expect(task.isCompleted, isFalse);
    expect(task.userId, 2);
  });

  test('copyWith cambia solo lo indicado', () {
    const task = Task(
      id: 1,
      title: 'Original',
      description: 'Descripción',
      priority: 'Media',
      isCompleted: false,
      userId: 1,
    );

    final copy = task.copyWith(title: 'Editada', isCompleted: true);

    expect(copy.title, 'Editada');
    expect(copy.isCompleted, isTrue);
    expect(copy.id, task.id);
    expect(copy.priority, task.priority);
    expect(task.title, 'Original');
  });
}

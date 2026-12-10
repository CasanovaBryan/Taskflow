import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  testWidgets('form asks for a title', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskFormScreen()),
      ),
    );

    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(find.text('Escribe un título.'), findsOneWidget);
  });

  testWidgets('list shows the empty state', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);
  });

  testWidgets('search filters tasks and clear restores the full list', (
    tester,
  ) async {
    final completed = Task(
      id: 1,
      title: 'Entregar informe',
      description: '',
      priority: 'Alta',
      isCompleted: true,
      userId: 1,
    );
    final pending = Task(
      id: 2,
      title: 'Entregar proyecto',
      description: '',
      priority: 'Media',
      isCompleted: false,
      userId: 1,
    );
    final model = TasksViewModel(FakeTaskRepository([completed, pending]));
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField), 'ENTREGAR');
    await tester.pump();
    expect(find.text('Entregar informe'), findsOneWidget);
    expect(find.text('Entregar proyecto'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.text('Entregar informe'), findsNothing);
    expect(find.text('Entregar proyecto'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'sin coincidencias');
    await tester.pump();
    expect(find.text('No hay resultados para estos filtros.'), findsOneWidget);

    await tester.tap(find.text('Limpiar filtros'));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Entregar informe'), findsOneWidget);
    expect(find.text('Entregar proyecto'), findsOneWidget);
  });
}

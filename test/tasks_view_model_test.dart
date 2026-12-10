import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('is empty after loading zero tasks', () async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('exposes a repository failure after loading fails', () async {
    const failure = TaskFailure('No se pudieron cargar las tareas.');
    final model = TasksViewModel(
      FakeTaskRepository([], getTasksError: failure),
    );

    await model.loadTasks();

    expect(model.isEmpty, isFalse);
    expect(model.errorMessage, failure.message);
    expect(model.isLoading, isFalse);
  });

  test(
    'filters tasks without changing the original list and clears filters',
    () async {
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

      model.setQuery('ENTREGAR');
      model.setOnlyPending(true);
      expect(model.visibleTasks, [pending]);
      expect(model.tasks, [completed, pending]);

      model.clearFilters();
      expect(model.query, isEmpty);
      expect(model.onlyPending, isFalse);
      expect(model.visibleTasks, [completed, pending]);
    },
  );
}

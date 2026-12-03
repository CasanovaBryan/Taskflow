import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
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
}

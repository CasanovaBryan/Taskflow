import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/remote_task_repository.dart';
import 'package:taskflow/features/tasks/data/task_api_service.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

void main() {
  group('RemoteTaskRepository.getTasks', () {
    test('describes timeout errors', () async {
      final repository = RemoteTaskRepository(
        _FailingTaskApiService(
          DioException(
            requestOptions: RequestOptions(path: '/todos'),
            type: DioExceptionType.receiveTimeout,
          ),
        ),
      );

      await expectLater(
        repository.getTasks(),
        throwsA(
          isA<TaskFailure>().having(
            (failure) => failure.message,
            'message',
            'El servidor tardó demasiado.',
          ),
        ),
      );
    });

    test('includes the HTTP status for server responses', () async {
      final requestOptions = RequestOptions(path: '/todos');
      final repository = RemoteTaskRepository(
        _FailingTaskApiService(
          DioException(
            requestOptions: requestOptions,
            response: Response(requestOptions: requestOptions, statusCode: 503),
          ),
        ),
      );

      await expectLater(
        repository.getTasks(),
        throwsA(
          isA<TaskFailure>().having(
            (failure) => failure.message,
            'message',
            'La API respondió con HTTP 503.',
          ),
        ),
      );
    });

    test('describes connection and malformed-data errors', () async {
      final connectionFailure = RemoteTaskRepository(
        _FailingTaskApiService(
          DioException(
            requestOptions: RequestOptions(path: '/todos'),
            type: DioExceptionType.connectionError,
          ),
        ),
      );
      final formatFailure = RemoteTaskRepository(
        _FailingTaskApiService(const FormatException()),
      );

      await expectLater(
        connectionFailure.getTasks(),
        throwsA(
          isA<TaskFailure>().having(
            (failure) => failure.message,
            'message',
            'Revisa tu conexión a internet.',
          ),
        ),
      );
      await expectLater(
        formatFailure.getTasks(),
        throwsA(
          isA<TaskFailure>().having(
            (failure) => failure.message,
            'message',
            'La API devolvió datos inesperados.',
          ),
        ),
      );
    });
  });

  test('prevents a second create while the first is pending', () async {
    final repository = _PendingCreateRepository();
    final viewModel = TasksViewModel(repository);
    final firstCreate = viewModel.createTask('Tarea', '', 'Media');

    expect(viewModel.isSaving, isTrue);
    expect(await viewModel.createTask('Duplicada', '', 'Media'), isFalse);
    expect(repository.createCalls, 1);

    repository.createCompleter.complete(_task);
    expect(await firstCreate, isTrue);
    expect(viewModel.isSaving, isFalse);
    expect(viewModel.tasks, [_task]);
  });

  test('shows a domain failure message after loading fails', () async {
    final viewModel = TasksViewModel(_FailingLoadRepository());

    await viewModel.loadTasks();

    expect(viewModel.errorMessage, 'Revisa tu conexión a internet.');
    expect(viewModel.isLoading, isFalse);
  });
}

class _FailingTaskApiService extends TaskApiService {
  _FailingTaskApiService(this.error);

  final Object error;

  @override
  Future<List<Task>> getTasks() async => throw error;
}

class _PendingCreateRepository implements TaskRepository {
  final createCompleter = Completer<Task>();
  int createCalls = 0;

  @override
  Future<List<Task>> getTasks() async => [];

  @override
  void save(Task task) {}

  @override
  Future<Task> createTask(String title, String description, String priority) {
    createCalls++;
    return createCompleter.future;
  }

  @override
  Future<void> updateTask(Task task) async {}

  @override
  Future<void> deleteTask(int id) async {}
}

class _FailingLoadRepository implements TaskRepository {
  @override
  Future<List<Task>> getTasks() async {
    throw const TaskFailure('Revisa tu conexión a internet.');
  }

  @override
  void save(Task task) {}

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async => _task;

  @override
  Future<void> updateTask(Task task) async {}

  @override
  Future<void> deleteTask(int id) async {}
}

const _task = Task(
  id: 1,
  title: 'Tarea',
  description: '',
  priority: 'Media',
  isCompleted: false,
  userId: 1,
);

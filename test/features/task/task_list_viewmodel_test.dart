import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/domain/usecases/task_usecases.dart';
import 'package:focusflow/features/task/presentation/intents/task_intents.dart';
import 'package:focusflow/features/task/presentation/states/task_state.dart';
import 'package:focusflow/features/task/presentation/viewmodels/task_list_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockGetAllTasksUseCase extends Mock implements GetAllTasksUseCase {}

class MockDeleteTaskUseCase extends Mock implements DeleteTaskUseCase {}

class MockSearchTasksUseCase extends Mock implements SearchTasksUseCase {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

final _now = DateTime(2026, 4, 11);

TaskEntity _task({
  String id = '1',
  String title = 'Test Task',
  TaskStatus status = TaskStatus.todo,
}) =>
    TaskEntity(
      id: id,
      title: title,
      priority: Priority.medium,
      status: status,
      createdAt: _now,
      updatedAt: _now,
    );

void main() {
  late MockGetAllTasksUseCase mockGetAll;
  late MockDeleteTaskUseCase mockDelete;
  late MockSearchTasksUseCase mockSearch;
  late ProviderContainer container;

  setUp(() {
    mockGetAll = MockGetAllTasksUseCase();
    mockDelete = MockDeleteTaskUseCase();
    mockSearch = MockSearchTasksUseCase();
  });

  tearDown(() {
    container.dispose();
  });

  /// Creates a [ProviderContainer] and keeps a listener on the
  /// taskListViewmodel so auto-dispose does not kill it mid-test.
  ProviderContainer createContainer() {
    container = ProviderContainer(
      overrides: [
        getAllTasksUseCaseProvider.overrideWith((_) => mockGetAll),
        deleteTaskUseCaseProvider.overrideWith((_) => mockDelete),
        searchTasksUseCaseProvider.overrideWith((_) => mockSearch),
      ],
    );
    // Keep the auto-dispose provider alive for the duration of the test.
    container.listen(taskListViewmodelProvider, (_, __) {});
    return container;
  }

  // -----------------------------------------------------------------------
  // Tests
  // -----------------------------------------------------------------------

  group('TaskListViewmodel', () {
    group('invalidate', () {
      // Creating a task invalidates this provider; the list must reload.
      test('reloads the tasks after being invalidated', () async {
        when(() => mockGetAll())
            .thenAnswer((_) async => Right([_task(id: '1')]));
        final c = createContainer();
        await Future<void>.delayed(Duration.zero);

        when(() => mockGetAll())
            .thenAnswer((_) async => Right([_task(id: '1'), _task(id: '2')]));
        c.invalidate(taskListViewmodelProvider);
        c.read(taskListViewmodelProvider);
        await Future<void>.delayed(Duration.zero);

        final state = c.read(taskListViewmodelProvider);
        expect(state, isA<TaskListLoaded>());
        expect((state as TaskListLoaded).tasks, hasLength(2));
      });
    });

    group('initial load', () {
      test('emits loading then loaded state on successful load', () async {
        final tasks = [_task(id: '1'), _task(id: '2')];
        when(() => mockGetAll()).thenAnswer((_) async => Right(tasks));

        final c = createContainer();

        // Allow the async _loadTasks to complete.
        await Future<void>.delayed(Duration.zero);

        final state = c.read(taskListViewmodelProvider);
        expect(state, isA<TaskListLoaded>());
        expect((state as TaskListLoaded).tasks, equals(tasks));
      });

      test('emits error state when load fails', () async {
        when(() => mockGetAll()).thenAnswer(
          (_) async => const Left(Failure.server(message: 'server down')),
        );

        final c = createContainer();
        await Future<void>.delayed(Duration.zero);

        final state = c.read(taskListViewmodelProvider);
        expect(state, isA<TaskListError>());
        expect(
          (state as TaskListError).message,
          contains('server down'),
        );
      });
    });

    group('filter by status', () {
      test('returns only tasks matching the given status', () async {
        final tasks = [
          _task(id: '1', status: TaskStatus.todo),
          _task(id: '2', status: TaskStatus.done),
          _task(id: '3', status: TaskStatus.inProgress),
        ];
        when(() => mockGetAll()).thenAnswer((_) async => Right(tasks));

        final c = createContainer();
        final notifier = c.read(taskListViewmodelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier
            .handleIntent(const TaskListIntent.filter(TaskStatus.done));

        final state = c.read(taskListViewmodelProvider);
        expect(state, isA<TaskListLoaded>());
        final loaded = state as TaskListLoaded;
        expect(loaded.tasks.length, 1);
        expect(loaded.tasks.first.id, '2');
        expect(loaded.filter, TaskStatus.done);
      });

      test('returns all tasks when filter is null', () async {
        final tasks = [
          _task(id: '1', status: TaskStatus.todo),
          _task(id: '2', status: TaskStatus.done),
        ];
        when(() => mockGetAll()).thenAnswer((_) async => Right(tasks));

        final c = createContainer();
        final notifier = c.read(taskListViewmodelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(const TaskListIntent.filter(null));

        final state = c.read(taskListViewmodelProvider) as TaskListLoaded;
        expect(state.tasks.length, 2);
        expect(state.filter, isNull);
      });
    });

    group('search tasks', () {
      test('delegates to searchTasks use case', () async {
        final allTasks = [_task(id: '1', title: 'Buy milk')];
        final searchResults = [_task(id: '1', title: 'Buy milk')];

        when(() => mockGetAll()).thenAnswer((_) async => Right(allTasks));
        when(() => mockSearch('milk'))
            .thenAnswer((_) async => Right(searchResults));

        final c = createContainer();
        final notifier = c.read(taskListViewmodelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(const TaskListIntent.search('milk'));

        final state = c.read(taskListViewmodelProvider) as TaskListLoaded;
        expect(state.tasks, equals(searchResults));
      });

      test('empty query reloads all tasks', () async {
        final allTasks = [_task(id: '1'), _task(id: '2')];
        when(() => mockGetAll()).thenAnswer((_) async => Right(allTasks));

        final c = createContainer();
        final notifier = c.read(taskListViewmodelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(const TaskListIntent.search(''));

        final state = c.read(taskListViewmodelProvider) as TaskListLoaded;
        expect(state.tasks.length, 2);
        verifyNever(() => mockSearch(any()));
      });
    });

    group('delete task', () {
      test('removes task from list and reloads', () async {
        final tasks = [_task(id: '1'), _task(id: '2')];
        final tasksAfterDelete = [_task(id: '2')];

        var callCount = 0;
        when(() => mockGetAll()).thenAnswer((_) async {
          callCount++;
          return Right(callCount <= 1 ? tasks : tasksAfterDelete);
        });
        when(() => mockDelete('1')).thenAnswer((_) async => const Right(null));

        final c = createContainer();
        final notifier = c.read(taskListViewmodelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(const TaskListIntent.delete('1'));
        // _deleteTaskById fires _loadTasks() without awaiting inside fold;
        // give it a microtask to settle.
        await Future<void>.delayed(Duration.zero);

        final state = c.read(taskListViewmodelProvider) as TaskListLoaded;
        expect(state.tasks.length, 1);
        expect(state.tasks.first.id, '2');
        verify(() => mockDelete('1')).called(1);
      });

      test('emits error when delete fails', () async {
        when(() => mockGetAll())
            .thenAnswer((_) async => Right([_task(id: '1')]));
        when(() => mockDelete('1')).thenAnswer(
          (_) async => const Left(Failure.server(message: 'delete failed')),
        );

        final c = createContainer();
        final notifier = c.read(taskListViewmodelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(const TaskListIntent.delete('1'));

        final state = c.read(taskListViewmodelProvider);
        expect(state, isA<TaskListError>());
        expect(
          (state as TaskListError).message,
          contains('delete failed'),
        );
      });
    });

    group('refresh', () {
      test('reloads tasks from use case', () async {
        final tasks = [_task(id: '1')];
        when(() => mockGetAll()).thenAnswer((_) async => Right(tasks));

        final c = createContainer();
        final notifier = c.read(taskListViewmodelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        // Verify it was called once on build.
        verify(() => mockGetAll()).called(1);

        await notifier.handleIntent(const TaskListIntent.refresh());

        // Called again on refresh.
        verify(() => mockGetAll()).called(1);

        final state = c.read(taskListViewmodelProvider) as TaskListLoaded;
        expect(state.tasks, equals(tasks));
      });
    });
  });
}

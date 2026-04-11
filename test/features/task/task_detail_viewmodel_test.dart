import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/domain/usecases/task_usecases.dart';
import 'package:focusflow/features/task/presentation/intents/task_intents.dart';
import 'package:focusflow/features/task/presentation/states/task_state.dart';
import 'package:focusflow/features/task/presentation/viewmodels/task_detail_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockGetTaskByIdUseCase extends Mock implements GetTaskByIdUseCase {}

class MockUpdateTaskUseCase extends Mock implements UpdateTaskUseCase {}

class MockCreateTaskUseCase extends Mock implements CreateTaskUseCase {}

class FakeTaskEntity extends Fake implements TaskEntity {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

final _now = DateTime(2026, 4, 11);

TaskEntity _task({
  String id = 'task-1',
  String title = 'Test Task',
  TaskStatus status = TaskStatus.todo,
  Priority priority = Priority.medium,
  List<TaskEntity> subtasks = const [],
}) =>
    TaskEntity(
      id: id,
      title: title,
      priority: priority,
      status: status,
      subtasks: subtasks,
      createdAt: _now,
      updatedAt: _now,
    );

void main() {
  late MockGetTaskByIdUseCase mockGetById;
  late MockUpdateTaskUseCase mockUpdate;
  late MockCreateTaskUseCase mockCreate;
  late ProviderContainer container;

  setUpAll(() {
    registerFallbackValue(FakeTaskEntity());
  });

  setUp(() {
    mockGetById = MockGetTaskByIdUseCase();
    mockUpdate = MockUpdateTaskUseCase();
    mockCreate = MockCreateTaskUseCase();
  });

  tearDown(() {
    container.dispose();
  });

  /// Creates a container with overridden use-case providers.
  /// Automatically keeps a listener on the family provider for [taskId]
  /// so auto-dispose does not kill it mid-test.
  ProviderContainer createContainer({String taskId = 'task-1'}) {
    container = ProviderContainer(
      overrides: [
        getTaskByIdUseCaseProvider.overrideWith((_) => mockGetById),
        updateTaskUseCaseProvider.overrideWith((_) => mockUpdate),
        createTaskUseCaseProvider.overrideWith((_) => mockCreate),
      ],
    );
    container.listen(taskDetailViewmodelProvider(taskId), (_, __) {});
    return container;
  }

  // -----------------------------------------------------------------------
  // Tests
  // -----------------------------------------------------------------------

  group('TaskDetailViewmodel', () {
    group('load task by ID', () {
      test('loads task and emits loaded state', () async {
        final task = _task();
        when(() => mockGetById('task-1'))
            .thenAnswer((_) async => Right(task));

        final c = createContainer();
        await Future<void>.delayed(Duration.zero);

        final state = c.read(taskDetailViewmodelProvider('task-1'));
        expect(state, isA<TaskDetailLoaded>());
        expect((state as TaskDetailLoaded).task, equals(task));
      });

      test('emits error when task not found', () async {
        when(() => mockGetById('missing')).thenAnswer(
          (_) async => const Left(
            Failure.notFound(entity: 'Task', id: 'missing'),
          ),
        );

        final c = createContainer(taskId: 'missing');
        await Future<void>.delayed(Duration.zero);

        final state = c.read(taskDetailViewmodelProvider('missing'));
        expect(state, isA<TaskDetailError>());
      });

      test('does not load when taskId is "new"', () async {
        final c = createContainer(taskId: 'new');
        await Future<void>.delayed(Duration.zero);

        final state = c.read(taskDetailViewmodelProvider('new'));
        expect(state, isA<TaskDetailInitial>());
        verifyNever(() => mockGetById(any()));
      });
    });

    group('save new task', () {
      test('calls create use case for task with empty id', () async {
        final newTask = _task(id: '', title: 'New Task');
        final savedTask = _task(id: 'generated-uuid', title: 'New Task');

        when(() => mockCreate(any()))
            .thenAnswer((_) async => Right(savedTask));

        final c = createContainer(taskId: 'new');
        final notifier =
            c.read(taskDetailViewmodelProvider('new').notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(TaskDetailIntent.save(newTask));

        verify(() => mockCreate(any())).called(1);
        verifyNever(() => mockUpdate(any()));

        final state = c.read(taskDetailViewmodelProvider('new'));
        expect(state, isA<TaskDetailLoaded>());
        expect((state as TaskDetailLoaded).task, equals(savedTask));
      });

      test('calls create use case for task with id "new"', () async {
        final newTask = _task(id: 'new', title: 'New Task');
        final savedTask = _task(id: 'generated-uuid', title: 'New Task');

        when(() => mockCreate(any()))
            .thenAnswer((_) async => Right(savedTask));

        final c = createContainer(taskId: 'new');
        final notifier =
            c.read(taskDetailViewmodelProvider('new').notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(TaskDetailIntent.save(newTask));

        verify(() => mockCreate(any())).called(1);
        verifyNever(() => mockUpdate(any()));
      });
    });

    group('save existing task', () {
      test('calls update use case for task with existing id', () async {
        final existingTask = _task(id: 'task-1', title: 'Updated');
        final savedTask = _task(id: 'task-1', title: 'Updated');

        when(() => mockGetById('task-1'))
            .thenAnswer((_) async => Right(existingTask));
        when(() => mockUpdate(any()))
            .thenAnswer((_) async => Right(savedTask));

        final c = createContainer();
        final notifier =
            c.read(taskDetailViewmodelProvider('task-1').notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(TaskDetailIntent.save(existingTask));

        verify(() => mockUpdate(any())).called(1);
        verifyNever(() => mockCreate(any()));
      });
    });

    group('toggle status', () {
      test('cycles todo -> inProgress', () async {
        final task = _task(status: TaskStatus.todo);
        final updatedTask = _task(status: TaskStatus.inProgress);

        when(() => mockGetById('task-1'))
            .thenAnswer((_) async => Right(task));
        when(() => mockUpdate(any()))
            .thenAnswer((_) async => Right(updatedTask));

        final c = createContainer();
        final notifier =
            c.read(taskDetailViewmodelProvider('task-1').notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(const TaskDetailIntent.toggleStatus());

        final state = c.read(taskDetailViewmodelProvider('task-1'));
        expect(state, isA<TaskDetailLoaded>());
        expect(
          (state as TaskDetailLoaded).task.status,
          TaskStatus.inProgress,
        );
      });

      test('cycles inProgress -> done', () async {
        final task = _task(status: TaskStatus.inProgress);
        final updatedTask = _task(status: TaskStatus.done);

        when(() => mockGetById('task-1'))
            .thenAnswer((_) async => Right(task));
        when(() => mockUpdate(any()))
            .thenAnswer((_) async => Right(updatedTask));

        final c = createContainer();
        final notifier =
            c.read(taskDetailViewmodelProvider('task-1').notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(const TaskDetailIntent.toggleStatus());

        final state =
            c.read(taskDetailViewmodelProvider('task-1')) as TaskDetailLoaded;
        expect(state.task.status, TaskStatus.done);
      });

      test('cycles done -> todo', () async {
        final task = _task(status: TaskStatus.done);
        final updatedTask = _task(status: TaskStatus.todo);

        when(() => mockGetById('task-1'))
            .thenAnswer((_) async => Right(task));
        when(() => mockUpdate(any()))
            .thenAnswer((_) async => Right(updatedTask));

        final c = createContainer();
        final notifier =
            c.read(taskDetailViewmodelProvider('task-1').notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(const TaskDetailIntent.toggleStatus());

        final state =
            c.read(taskDetailViewmodelProvider('task-1')) as TaskDetailLoaded;
        expect(state.task.status, TaskStatus.todo);
      });

      test('does nothing if state is not loaded', () async {
        final c = createContainer(taskId: 'new');
        final notifier =
            c.read(taskDetailViewmodelProvider('new').notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(const TaskDetailIntent.toggleStatus());

        final state = c.read(taskDetailViewmodelProvider('new'));
        expect(state, isA<TaskDetailInitial>());
      });
    });

    group('add subtask', () {
      test('appends subtask to current task', () async {
        final task = _task();
        when(() => mockGetById('task-1'))
            .thenAnswer((_) async => Right(task));

        final c = createContainer();
        final notifier =
            c.read(taskDetailViewmodelProvider('task-1').notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.handleIntent(
          const TaskDetailIntent.addSubtask('Sub Task 1'),
        );
        // addSubtask is sync via handleIntent -> switch dispatches to _addSubtask
        // but handleIntent is async, so give it a tick.
        await Future<void>.delayed(Duration.zero);

        final state =
            c.read(taskDetailViewmodelProvider('task-1')) as TaskDetailLoaded;
        expect(state.task.subtasks.length, 1);
        expect(state.task.subtasks.first.title, 'Sub Task 1');
        expect(state.task.subtasks.first.parentTaskId, 'task-1');
        expect(state.task.subtasks.first.status, TaskStatus.todo);
        expect(state.task.subtasks.first.priority, Priority.medium);
      });

      test('does nothing if state is not loaded', () async {
        final c = createContainer(taskId: 'new');
        final notifier =
            c.read(taskDetailViewmodelProvider('new').notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.handleIntent(
          const TaskDetailIntent.addSubtask('Sub Task 1'),
        );
        await Future<void>.delayed(Duration.zero);

        final state = c.read(taskDetailViewmodelProvider('new'));
        expect(state, isA<TaskDetailInitial>());
      });
    });

    group('error on save', () {
      test('emits error state when create fails', () async {
        final newTask = _task(id: '', title: 'Failing Task');
        when(() => mockCreate(any())).thenAnswer(
          (_) async =>
              const Left(Failure.server(message: 'creation failed')),
        );

        final c = createContainer(taskId: 'new');
        final notifier =
            c.read(taskDetailViewmodelProvider('new').notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(TaskDetailIntent.save(newTask));

        final state = c.read(taskDetailViewmodelProvider('new'));
        expect(state, isA<TaskDetailError>());
        expect(
          (state as TaskDetailError).message,
          contains('creation failed'),
        );
      });

      test('emits error state when update fails', () async {
        final task = _task();
        when(() => mockGetById('task-1'))
            .thenAnswer((_) async => Right(task));
        when(() => mockUpdate(any())).thenAnswer(
          (_) async =>
              const Left(Failure.server(message: 'update failed')),
        );

        final c = createContainer();
        final notifier =
            c.read(taskDetailViewmodelProvider('task-1').notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.handleIntent(TaskDetailIntent.save(task));

        final state = c.read(taskDetailViewmodelProvider('task-1'));
        expect(state, isA<TaskDetailError>());
        expect(
          (state as TaskDetailError).message,
          contains('update failed'),
        );
      });
    });
  });
}

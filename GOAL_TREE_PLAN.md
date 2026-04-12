# Goal Tree Feature -- Implementation Plan

## What We're Building

A **Goal Tree** visualization that shows how small completed tasks roll up into bigger goals. Users create a goal, break it into tasks/subtasks, and watch the tree fill up as they complete work. It's a motivational view -- seeing progress visually.

```
        [Launch App] 🟡 60%
       /      |       \
  [Design]  [Backend]  [Marketing]
   ✅ 100%   🟡 75%    🔲 0%
   /    \      |    \
 [Logo] [UI]  [API] [DB]
  ✅     ✅    ✅    🔲
```

## What Already Exists

- `parentTaskId` field on TasksTable -- hierarchy is already in the DB
- `subtasks: List<TaskEntity>` on the entity -- nested structure ready
- Task statuses: todo, inProgress, done
- Tags with colors -- can be used for goal categorization
- Drift ORM with reactive streams (watch*)

## What's Missing

- No way to mark a task as a "goal" (top-level node)
- No `getTasksByParentId()` query in the DAO
- No recursive subtask fetching
- No graph/tree visualization widget
- No progress calculation (% complete based on subtask status)
- No 5th tab in the navigation

---

## Implementation Steps

### Phase 1: Data Layer (no UI changes yet)

**Step 1.1 -- Add `isGoal` column to TasksTable**

File: `lib/features/task/data/datasources/task_local_datasource.dart`

Add to TasksTable:
```dart
BoolColumn get isGoal => boolean().withDefault(const Constant(false))();
```

Add Drift schema migration in `app_database.dart` (increment schemaVersion, add migration step).

**Step 1.2 -- Add `isGoal` to TaskEntity**

File: `lib/features/task/domain/entities/task_entity.dart`

```dart
@Default(false) bool isGoal,
```

Update the DTO mapper to map this field.

**Step 1.3 -- Add hierarchy queries to TaskDao**

File: `lib/features/task/data/datasources/task_local_datasource.dart`

Add these methods:
```dart
// Get all root goals (isGoal=true, no parent)
Future<List<TasksTableData>> getAllGoals() {
  return (select(tasksTable)
    ..where((t) => t.isGoal.equals(true) & t.parentTaskId.isNull())
    ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
    .get();
}

Stream<List<TasksTableData>> watchAllGoals() {
  return (select(tasksTable)
    ..where((t) => t.isGoal.equals(true) & t.parentTaskId.isNull())
    ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
    .watch();
}

// Get direct children of a task
Future<List<TasksTableData>> getChildTasks(String parentId) {
  return (select(tasksTable)
    ..where((t) => t.parentTaskId.equals(parentId))
    ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
    .get();
}

Stream<List<TasksTableData>> watchChildTasks(String parentId) {
  return (select(tasksTable)
    ..where((t) => t.parentTaskId.equals(parentId))
    ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
    .watch();
}
```

**Step 1.4 -- Add to TaskRepository interface + implementation**

File: `lib/features/task/domain/repositories/task_repository.dart`
```dart
ResultFuture<List<TaskEntity>> getAllGoals();
Stream<List<TaskEntity>> watchAllGoals();
ResultFuture<List<TaskEntity>> getChildTasks(String parentId);
```

Update the repository implementation to call the new DAO methods.

**Step 1.5 -- Run code generation**

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

### Phase 2: Goal Tree Feature Structure

**Step 2.1 -- Create feature directory**

```
lib/features/goal_tree/
  domain/
    entities/
      goal_tree_node.dart       # Tree node with progress calculation
  presentation/
    pages/
      goal_tree_page.dart       # Main page (list of goals)
      goal_detail_page.dart     # Single goal's tree view
    view_models/
      goal_tree_view_model.dart # Riverpod provider
    widgets/
      goal_card.dart            # Goal summary card with progress
      tree_view.dart            # The tree visualization widget
      tree_node_widget.dart     # Individual node in the tree
```

**Step 2.2 -- GoalTreeNode entity**

File: `lib/features/goal_tree/domain/entities/goal_tree_node.dart`

```dart
@freezed
class GoalTreeNode with _$GoalTreeNode {
  const GoalTreeNode._();

  const factory GoalTreeNode({
    required TaskEntity task,
    @Default([]) List<GoalTreeNode> children,
  }) = _GoalTreeNode;

  // Recursive progress: leaf nodes are 0 or 1, parent = avg of children
  double get progress {
    if (children.isEmpty) {
      return task.status == TaskStatus.done ? 1.0 : 0.0;
    }
    return children.map((c) => c.progress).reduce((a, b) => a + b) / children.length;
  }

  int get totalTasks => 1 + children.fold(0, (sum, c) => sum + c.totalTasks);
  int get completedTasks =>
      (task.status == TaskStatus.done ? 1 : 0) +
      children.fold(0, (sum, c) => sum + c.completedTasks);
}
```

**Step 2.3 -- GoalTree ViewModel**

File: `lib/features/goal_tree/presentation/view_models/goal_tree_view_model.dart`

Riverpod provider that:
1. Watches all goals from the repository
2. For each goal, recursively fetches children to build the tree
3. Exposes `List<GoalTreeNode>` for the UI

---

### Phase 3: UI -- Goal Tree Page

**Step 3.1 -- Goal list page**

File: `lib/features/goal_tree/presentation/pages/goal_tree_page.dart`

Shows all goals as cards. Each card displays:
- Goal title
- Circular progress indicator (% complete)
- `X/Y tasks done`
- Tag color strip
- Tap to open tree detail view

**Step 3.2 -- Create Goal dialog**

Reuse the existing task creation flow but with `isGoal: true`. User sets:
- Goal title
- Description (optional)
- Priority
- Due date (optional)
- Tags

**Step 3.3 -- Add tasks to a goal**

From the goal detail page, user can:
- Add a direct child task (milestone/phase)
- Add subtasks under any child (nested)
- Link existing tasks to the goal (set parentTaskId)

---

### Phase 4: UI -- Tree Visualization

**Step 4.1 -- Tree view widget**

File: `lib/features/goal_tree/presentation/widgets/tree_view.dart`

A custom widget using `CustomPaint` or a `Stack` with positioned nodes:
- Root goal at the top
- Children spread horizontally below
- Lines connecting parent to children
- Scrollable/zoomable with `InteractiveViewer`

**Step 4.2 -- Tree node widget**

File: `lib/features/goal_tree/presentation/widgets/tree_node_widget.dart`

Each node shows:
- Colored circle: green (done), amber (in progress), gray (todo)
- Task title (truncated)
- Mini progress arc if it has children
- Tap to expand/collapse children or open task detail

Color scheme:
```
Done       → Green  (#4CAF50)
In Progress → Amber  (#FFC107)
Todo       → Gray   (#9E9E9E)
```

**Step 4.3 -- Animations**

When a task is marked done:
- Node fills green with a satisfying animation
- Progress arcs on parent nodes update
- Confetti/pulse effect on the completed node (optional, use flutter_animate which is already a dependency)

---

### Phase 5: Navigation

**Step 5.1 -- Add route**

File: `lib/app/router/app_router.dart`

```dart
static const goals = '/goals';
```

Add GoRoute inside the ShellRoute:
```dart
GoRoute(
  path: AppRoutes.goals,
  pageBuilder: (context, state) => const NoTransitionPage(
    child: GoalTreePage(),
  ),
),
```

Add goal detail route:
```dart
GoRoute(
  parentNavigatorKey: _rootNavigatorKey,
  path: '/goals/:id',
  builder: (context, state) {
    final goalId = state.pathParameters['id']!;
    return GoalDetailPage(goalId: goalId);
  },
),
```

**Step 5.2 -- Add 5th tab to AppShell**

File: `lib/app/router/app_shell.dart`

Add to `_currentIndex`:
```dart
if (location.startsWith(AppRoutes.goals)) return 4;
```

Add navigation destination:
```dart
NavigationDestination(
  icon: Icon(Icons.account_tree_outlined),
  selectedIcon: Icon(Icons.account_tree),
  label: 'Goals',
),
```

Update `onDestinationSelected` switch to handle case 4.

---

### Phase 6: Integration

**Step 6.1 -- Task completion triggers tree update**

The existing task update flow already goes through the repository. Since we use reactive streams (`watch*`), the goal tree will auto-update when any task's status changes.

**Step 6.2 -- AI Agent integration**

Update the agent's function calling schema to support:
- `createGoal(title, description?)` -- creates a task with isGoal=true
- `addTaskToGoal(goalId, title, priority?)` -- creates child task under a goal
- `getGoalProgress(goalId)` -- returns progress stats

File: `lib/features/agent_chat/domain/entities/chat_entity.dart` -- add new AgentAction variants.

**Step 6.3 -- Task list page filter**

On the existing Tasks tab, optionally hide goal-type tasks from the flat list (or show them with a goal icon badge) so they don't clutter the daily task view.

---

## Build Order

| Order | Phase | Effort | Depends On |
|-------|-------|--------|------------|
| 1 | Phase 1: Data layer | ~2 hours | Nothing |
| 2 | Phase 2: Feature structure + entities | ~1 hour | Phase 1 |
| 3 | Phase 5: Navigation (stub pages) | ~30 min | Phase 2 |
| 4 | Phase 3: Goal list page | ~2 hours | Phase 2, 5 |
| 5 | Phase 4: Tree visualization | ~4 hours | Phase 3 |
| 6 | Phase 6: Integration | ~2 hours | Phase 4 |

**Total: ~12 hours of implementation**

## Dependencies

No new packages required. Everything can be built with:
- `flutter_animate` (already installed) -- for completion animations
- `CustomPaint` or `Stack` -- for tree layout (built into Flutter)
- `InteractiveViewer` -- for zoom/pan (built into Flutter)

Optional nice-to-have:
- `graphview` package -- if custom tree layout gets too complex, but try without it first

## Key Decisions

1. **isGoal flag vs. separate GoalsTable** -- Flag is simpler. A goal IS a task with children. No new table, no data duplication, subtask relationship already works.

2. **Tree layout algorithm** -- Start with a simple top-down tree using `Column` + `Row` nesting. If trees get complex (10+ nodes wide), switch to `CustomPaint` with Reingold-Tilford algorithm.

3. **Progress calculation** -- Recursive average of children. A goal with 3 milestones, where 2 are done = 66%. Leaf tasks are binary (0% or 100%).

4. **5 tabs** -- Android Material 3 supports up to 5 bottom nav items. We're at the limit. If more features come later, consider moving to a drawer.

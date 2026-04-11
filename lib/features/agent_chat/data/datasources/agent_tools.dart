/// Claude tool_use function-calling schemas for the FocusFlow agent.
///
/// Each entry follows the Claude messages API tool definition format:
/// `{ name, description, input_schema }`.
const List<Map<String, dynamic>> agentToolDefinitions = [
  {
    'name': 'create_task',
    'description':
        'Create a new task in the user\'s task list with an optional '
            'priority and due date.',
    'input_schema': {
      'type': 'object',
      'properties': {
        'title': {
          'type': 'string',
          'description': 'Short title of the task.',
        },
        'description': {
          'type': 'string',
          'description': 'Optional longer description of the task.',
        },
        'priority': {
          'type': 'string',
          'enum': ['low', 'medium', 'high', 'critical'],
          'description': 'Priority level. Defaults to medium if omitted.',
        },
        'due_date': {
          'type': 'string',
          'description': 'Due date in ISO-8601 format (e.g. 2026-04-12).',
        },
      },
      'required': ['title'],
    },
  },
  {
    'name': 'update_task',
    'description': 'Update an existing task\'s properties.',
    'input_schema': {
      'type': 'object',
      'properties': {
        'task_id': {
          'type': 'string',
          'description': 'The unique identifier of the task to update.',
        },
        'title': {
          'type': 'string',
          'description': 'New title for the task.',
        },
        'description': {
          'type': 'string',
          'description': 'New description for the task.',
        },
        'priority': {
          'type': 'string',
          'enum': ['low', 'medium', 'high', 'critical'],
          'description': 'New priority level.',
        },
        'status': {
          'type': 'string',
          'enum': ['todo', 'inProgress', 'done'],
          'description': 'New status for the task.',
        },
      },
      'required': ['task_id'],
    },
  },
  {
    'name': 'delete_task',
    'description': 'Permanently delete a task by its ID.',
    'input_schema': {
      'type': 'object',
      'properties': {
        'task_id': {
          'type': 'string',
          'description': 'The unique identifier of the task to delete.',
        },
      },
      'required': ['task_id'],
    },
  },
  {
    'name': 'search_tasks',
    'description':
        'Search for tasks matching a text query, optionally filtered by '
            'status.',
    'input_schema': {
      'type': 'object',
      'properties': {
        'query': {
          'type': 'string',
          'description': 'Free-text search query.',
        },
        'status_filter': {
          'type': 'string',
          'enum': ['todo', 'inProgress', 'done'],
          'description': 'Optional status filter.',
        },
      },
      'required': ['query'],
    },
  },
  {
    'name': 'get_tasks_for_date',
    'description': 'Retrieve all tasks scheduled for a specific date.',
    'input_schema': {
      'type': 'object',
      'properties': {
        'date': {
          'type': 'string',
          'description': 'The date in ISO-8601 format (e.g. 2026-04-12).',
        },
      },
      'required': ['date'],
    },
  },
  {
    'name': 'start_pomodoro',
    'description':
        'Start a Pomodoro focus session, optionally linked to a task.',
    'input_schema': {
      'type': 'object',
      'properties': {
        'task_id': {
          'type': 'string',
          'description':
              'Optional task ID to link this pomodoro session to.',
        },
      },
      'required': [],
    },
  },
  {
    'name': 'get_daily_summary',
    'description':
        'Get a summary of the user\'s productivity for today, including '
            'completed tasks, focus time, and remaining items.',
    'input_schema': {
      'type': 'object',
      'properties': {},
      'required': [],
    },
  },
  {
    'name': 'suggest_schedule',
    'description':
        'Suggest an optimised schedule of time blocks for a given date '
            'based on existing tasks and priorities.',
    'input_schema': {
      'type': 'object',
      'properties': {
        'date': {
          'type': 'string',
          'description': 'The date in ISO-8601 format (e.g. 2026-04-12).',
        },
      },
      'required': ['date'],
    },
  },
];

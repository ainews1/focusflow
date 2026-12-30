// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => 'Tasks';

  @override
  String get calendar => 'Calendar';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => 'Agent';

  @override
  String get noTasks => 'No tasks yet';

  @override
  String get noTasksSubtitle => 'Tap + to create your first task';

  @override
  String get createTask => 'Create Task';

  @override
  String get editTask => 'Edit Task';

  @override
  String get deleteTask => 'Delete Task';

  @override
  String get deleteTaskConfirm => 'Are you sure you want to delete this task?';

  @override
  String get title => 'Title';

  @override
  String get description => 'Description';

  @override
  String get priority => 'Priority';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityCritical => 'Critical';

  @override
  String get statusTodo => 'To Do';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusDone => 'Done';

  @override
  String get dueDate => 'Due Date';

  @override
  String get tags => 'Tags';

  @override
  String get subtasks => 'Subtasks';

  @override
  String get addSubtask => 'Add subtask';

  @override
  String get estimatedPomodoros => 'Estimated Pomodoros';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get search => 'Search tasks...';

  @override
  String get all => 'All';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get overdue => 'Overdue';

  @override
  String get pomodoroWork => 'Focus Time';

  @override
  String get pomodoroShortBreak => 'Short Break';

  @override
  String get pomodoroLongBreak => 'Long Break';

  @override
  String get pomodoroStart => 'Start';

  @override
  String get pomodoroPause => 'Pause';

  @override
  String get pomodoroResume => 'Resume';

  @override
  String get pomodoroReset => 'Reset';

  @override
  String get pomodoroSkip => 'Skip';

  @override
  String get pomodoroSessions => 'Sessions';

  @override
  String get pomodoroFocusTime => 'Focus Time';

  @override
  String get pomodoroStreak => 'Streak';

  @override
  String get pomodoroSettings => 'Timer Settings';

  @override
  String get workDuration => 'Work Duration';

  @override
  String get shortBreakDuration => 'Short Break';

  @override
  String get longBreakDuration => 'Long Break';

  @override
  String get sessionsBeforeLongBreak => 'Sessions Before Long Break';

  @override
  String get autoStartBreaks => 'Auto-start Breaks';

  @override
  String get autoStartWork => 'Auto-start Work';

  @override
  String get chatPlaceholder => 'Ask me anything...';

  @override
  String get chatSuggestionSchedule => 'What\'s my schedule?';

  @override
  String get chatSuggestionCreate => 'Create a task';

  @override
  String get chatSuggestionFocus => 'Start focus session';

  @override
  String get chatSuggestionSummary => 'Summarize today';

  @override
  String get clearChat => 'Clear Chat';

  @override
  String get retry => 'Retry';

  @override
  String get error => 'Something went wrong';

  @override
  String get noInternet => 'No internet connection';

  @override
  String get month => 'Month';

  @override
  String get week => 'Week';

  @override
  String get day => 'Day';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'System default';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get navFocus => 'Focus';

  @override
  String get navGoals => 'Goals';

  @override
  String get quickAdd => 'Quick add';

  @override
  String get quickAddBar => 'Quick add a task…';

  @override
  String get quickAddHint => 'Call Jonas Friday 3pm, urgent';

  @override
  String get quickAddReadByAi => 'Read by AI. Edit the text to try again.';

  @override
  String get quickAddReadOffline => 'Read offline. Edit the text to try again.';

  @override
  String get quickAddRead => 'Read it';

  @override
  String get addTask => 'Add task';

  @override
  String get taskSaveFailed => 'Could not save the task.';

  @override
  String taskAdded(String title) {
    return 'Added \"$title\"';
  }

  @override
  String get taskSaved => 'Task saved';

  @override
  String get newTask => 'New Task';

  @override
  String get titleRequired => 'Title is required';

  @override
  String get status => 'Status';

  @override
  String dueOn(String date) {
    return 'Due: $date';
  }

  @override
  String get setDueDate => 'Set due date';

  @override
  String get addTag => 'Add Tag';

  @override
  String get tagName => 'Tag name';

  @override
  String get add => 'Add';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String deleteForeverMessage(String title) {
    return '\"$title\" will be permanently deleted.';
  }

  @override
  String deleteWithSubtasksMessage(String title) {
    return '\"$title\" and all its sub-tasks will be permanently deleted.';
  }

  @override
  String get emptyTasksTitle => 'Nothing on your list';

  @override
  String get emptyTasksBody =>
      'Add a task, or find your goal steps under Goals. Steps show up here when they are due or scheduled today.';

  @override
  String get changeStatus => 'Change status';

  @override
  String get greetingNight => 'Still up?';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get focusing => 'Focusing';

  @override
  String get paused => 'Paused';

  @override
  String get breakLabel => 'Break';

  @override
  String get startFocus => 'Start focus';

  @override
  String doneToday(int count) {
    return '$count done today';
  }

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get niceWork => 'Nice work';

  @override
  String get planMyDay => 'Plan my day';

  @override
  String get planMyDaySubtitle => 'AI fills your calendar';

  @override
  String get planMyDayPrompt =>
      'Plan my day: schedule my open tasks into the calendar, most important first, with breaks.';

  @override
  String get planWithAi => 'Plan with AI';

  @override
  String planDatePrompt(String date) {
    return 'Plan $date: schedule my open tasks into the calendar, most important first, with breaks.';
  }

  @override
  String get noTasksScheduled => 'No tasks scheduled';

  @override
  String get skipBreak => 'Skip Break';

  @override
  String get newSession => 'New Session';

  @override
  String get selectTask => 'Select a task';

  @override
  String get suggestBreakDown => 'Break down a goal';

  @override
  String get suggestBreakDownPrompt =>
      'Help me break a goal into steps. Ask me what the goal is.';

  @override
  String get suggestNow => 'What should I do now?';

  @override
  String get suggestNowPrompt =>
      'Look at my tasks and calendar and tell me the one thing to do now.';

  @override
  String get suggestProgress => 'How am I doing?';

  @override
  String get suggestProgressPrompt =>
      'Summarize my progress and what is overdue.';

  @override
  String get clearChatTitle => 'Clear this chat?';

  @override
  String get clearChatBody => 'Your tasks and saved memories are kept.';

  @override
  String get clear => 'Clear';

  @override
  String get aiSettingsAndMemory => 'AI settings and memory';

  @override
  String get needApiKey => 'Add an API key, or pick Ollama, to use the agent.';

  @override
  String get needApiKeyPhone => 'Add an API key to use the agent.';

  @override
  String get settings => 'Settings';

  @override
  String get chatWelcomeTitle => 'What are we doing?';

  @override
  String get chatWelcomeBody =>
      'I can plan your day, break down goals, manage tasks and start the timer.';

  @override
  String get chatHint => 'Ask FocusFlow…';

  @override
  String get stop => 'Stop';

  @override
  String get send => 'Send';

  @override
  String get aiSettings => 'AI settings';

  @override
  String get provider => 'Provider';

  @override
  String get model => 'Model';

  @override
  String get loadModels => 'Load my models';

  @override
  String get customModel => 'Custom model';

  @override
  String get modelId => 'Model ID';

  @override
  String get typeModelId => 'Type an ID';

  @override
  String get noModels => 'The provider returned no models.';

  @override
  String loadModelsFailed(String error) {
    return 'Could not load models: $error';
  }

  @override
  String get getKey => 'Get a key';

  @override
  String get removeKey => 'Remove key';

  @override
  String get apiKey => 'API key';

  @override
  String get replaceKey => 'Replace saved key';

  @override
  String providerApiKey(String provider) {
    return '$provider API key';
  }

  @override
  String get runsLocally => 'Runs on this computer, no key needed';

  @override
  String get keySaved => 'Key saved';

  @override
  String get noKeyYet => 'No key yet';

  @override
  String get memory => 'Memory';

  @override
  String get memoryEmpty => 'Nothing remembered yet';

  @override
  String get memoryHint =>
      'Tell the agent how you work, e.g. \"I focus best before noon\".';

  @override
  String get forget => 'Forget';

  @override
  String get voiceInput => 'Voice input';

  @override
  String get voiceEnabled => 'Enabled with your Groq key';

  @override
  String get voiceNeedsKey => 'Add a free Groq key to dictate';

  @override
  String get privacyNote =>
      'Keys are kept in your system keychain. Your messages, tasks the agent looks up and remembered facts are sent to the selected provider.';

  @override
  String get stopRecording => 'Stop recording';

  @override
  String voiceError(String error) {
    return 'Voice error: $error';
  }

  @override
  String get micPermission => 'Microphone permission required';

  @override
  String get recordingNotFound => 'Recording file not found';

  @override
  String get recordingTooShort => 'Recording too short. Speak longer.';

  @override
  String transcriptionError(String error) {
    return 'Transcription error: $error';
  }

  @override
  String get actListTasks => 'Looked through your tasks';

  @override
  String actAddTask(String title) {
    return 'Add task: $title';
  }

  @override
  String actUpdateTask(String title) {
    return 'Update task: $title';
  }

  @override
  String get actUpdateATask => 'Update a task';

  @override
  String actDeleted(String title) {
    return 'Deleted \"$title\"';
  }

  @override
  String actDeleteConfirm(String title) {
    return 'Delete \"$title\"?';
  }

  @override
  String get actDeleteATask => 'Delete a task?';

  @override
  String actCheckedDate(String date) {
    return 'Checked $date';
  }

  @override
  String get actCheckedCalendar => 'Checked the calendar';

  @override
  String actPlanDate(int count, String date) {
    return 'Plan $date · blocks: $count';
  }

  @override
  String actPlanDay(int count) {
    return 'Plan the day · blocks: $count';
  }

  @override
  String actBreakDown(String title) {
    return 'Break down: $title';
  }

  @override
  String get actStartTimer => 'Start focus timer';

  @override
  String get actProgress => 'Checked your progress';

  @override
  String actRemember(String fact) {
    return 'Remember: $fact';
  }

  @override
  String get actForget => 'Forget a memory';

  @override
  String get untitled => 'Untitled';

  @override
  String get taskDeleteFailed =>
      'That task could not be deleted. It may already be gone.';

  @override
  String get goal => 'Goal';

  @override
  String get markDone => 'Mark as Done';

  @override
  String get reopenTask => 'Reopen Task';

  @override
  String get editInTasks => 'Edit in Tasks';

  @override
  String get deleteGoal => 'Delete Goal';

  @override
  String get removeTask => 'Remove Task';

  @override
  String get deleteGoalTitle => 'Delete goal?';

  @override
  String get removeTaskTitle => 'Remove task?';

  @override
  String get remove => 'Remove';

  @override
  String get taskName => 'Task name';

  @override
  String completedOf(int completed, int total) {
    return '$completed of $total completed';
  }

  @override
  String get task => 'Task';

  @override
  String get breakDownWithAi => 'Break down with AI';

  @override
  String get goalQuestion => 'What do you want to achieve?';

  @override
  String get goalHint => 'Release my EP by March';

  @override
  String get breakDown => 'Break down';

  @override
  String breakDownPrompt(String goal) {
    return 'Create a goal and break it into concrete steps with priorities and Pomodoro estimates: $goal';
  }

  @override
  String get newGoal => 'New goal';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get create => 'Create';

  @override
  String get createGoal => 'Create Goal';

  @override
  String get goalsEmptyTitle => 'Chart your path';

  @override
  String get goalsEmptyBody =>
      'Create a goal, break it into tasks.\nWatch your constellation light up.';

  @override
  String get treeHint =>
      'Tap to expand/collapse  •  Long press for actions  •  Drag to move';

  @override
  String get errTimeout =>
      'The request timed out. Check your connection and try again.';

  @override
  String get errUnreachable =>
      'Could not reach the server. Check your internet connection (or that Ollama is running).';

  @override
  String get errUnreachablePhone =>
      'Could not reach the server. Check your internet connection.';

  @override
  String errNetwork(String error) {
    return 'Network error: $error';
  }

  @override
  String errKeyRejected(String detail, int status) {
    return 'The API key was rejected ($status): $detail';
  }

  @override
  String errModelNotFound(String detail) {
    return 'Model or endpoint not found: $detail\nPick another model in AI settings.';
  }

  @override
  String errRateLimit(String detail) {
    return 'Rate limit or quota reached: $detail';
  }

  @override
  String errNoKey(String provider) {
    return 'No $provider API key yet. Add one in AI settings.';
  }

  @override
  String get errVoiceNoKey =>
      'Add your free Groq API key in AI settings to use voice input. Get one at console.groq.com/keys';

  @override
  String get errNoSpeech => 'No speech detected. Try again.';

  @override
  String get errVoiceKey => 'Invalid Groq API key. Check AI settings.';

  @override
  String get errTranscription => 'Transcription failed. Check your connection.';

  @override
  String get timerFocusDone => 'Focus session complete';

  @override
  String get timerBreakDone => 'Break is over';

  @override
  String get reportReply => 'Report reply';

  @override
  String get reportBody =>
      'The developer receives this reply, the model\'s name and your note. Nothing else is sent.';

  @override
  String get reportNote => 'What is wrong? (optional)';

  @override
  String get reportSent => 'Report sent. Thank you.';

  @override
  String get reportFailed => 'Could not send the report. Try again.';
}

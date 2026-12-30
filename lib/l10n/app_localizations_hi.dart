// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => 'कार्य';

  @override
  String get calendar => 'कैलेंडर';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => 'सहायक';

  @override
  String get noTasks => 'अभी कोई कार्य नहीं है';

  @override
  String get noTasksSubtitle => 'अपना पहला कार्य बनाने के लिए + दबाएँ';

  @override
  String get createTask => 'कार्य बनाएँ';

  @override
  String get editTask => 'कार्य संपादित करें';

  @override
  String get deleteTask => 'कार्य हटाएँ';

  @override
  String get deleteTaskConfirm => 'क्या आप वाकई इस कार्य को हटाना चाहते हैं?';

  @override
  String get title => 'शीर्षक';

  @override
  String get description => 'विवरण';

  @override
  String get priority => 'प्राथमिकता';

  @override
  String get priorityLow => 'कम';

  @override
  String get priorityMedium => 'मध्यम';

  @override
  String get priorityHigh => 'उच्च';

  @override
  String get priorityCritical => 'अत्यावश्यक';

  @override
  String get statusTodo => 'करना है';

  @override
  String get statusInProgress => 'प्रगति पर';

  @override
  String get statusDone => 'पूर्ण';

  @override
  String get dueDate => 'नियत तिथि';

  @override
  String get tags => 'टैग';

  @override
  String get subtasks => 'उप-कार्य';

  @override
  String get addSubtask => 'उप-कार्य जोड़ें';

  @override
  String get estimatedPomodoros => 'अनुमानित Pomodoro संख्या';

  @override
  String get save => 'सहेजें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get delete => 'हटाएँ';

  @override
  String get search => 'कार्य खोजें...';

  @override
  String get all => 'सभी';

  @override
  String get today => 'आज';

  @override
  String get tomorrow => 'कल';

  @override
  String get overdue => 'अतिदेय';

  @override
  String get pomodoroWork => 'फ़ोकस समय';

  @override
  String get pomodoroShortBreak => 'छोटा ब्रेक';

  @override
  String get pomodoroLongBreak => 'लंबा ब्रेक';

  @override
  String get pomodoroStart => 'शुरू करें';

  @override
  String get pomodoroPause => 'रोकें';

  @override
  String get pomodoroResume => 'जारी रखें';

  @override
  String get pomodoroReset => 'रीसेट करें';

  @override
  String get pomodoroSkip => 'छोड़ें';

  @override
  String get pomodoroSessions => 'सत्र';

  @override
  String get pomodoroFocusTime => 'फ़ोकस समय';

  @override
  String get pomodoroStreak => 'लगातार';

  @override
  String get pomodoroSettings => 'टाइमर सेटिंग्स';

  @override
  String get workDuration => 'कार्य अवधि';

  @override
  String get shortBreakDuration => 'छोटा ब्रेक';

  @override
  String get longBreakDuration => 'लंबा ब्रेक';

  @override
  String get sessionsBeforeLongBreak => 'लंबे ब्रेक से पहले सत्र';

  @override
  String get autoStartBreaks => 'ब्रेक अपने आप शुरू करें';

  @override
  String get autoStartWork => 'कार्य अपने आप शुरू करें';

  @override
  String get chatPlaceholder => 'कुछ भी पूछें...';

  @override
  String get chatSuggestionSchedule => 'मेरा शेड्यूल क्या है?';

  @override
  String get chatSuggestionCreate => 'एक कार्य बनाएँ';

  @override
  String get chatSuggestionFocus => 'फ़ोकस सत्र शुरू करें';

  @override
  String get chatSuggestionSummary => 'आज का सारांश';

  @override
  String get clearChat => 'चैट साफ़ करें';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get error => 'कुछ गड़बड़ हो गई';

  @override
  String get noInternet => 'इंटरनेट कनेक्शन नहीं है';

  @override
  String get month => 'महीना';

  @override
  String get week => 'सप्ताह';

  @override
  String get day => 'दिन';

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

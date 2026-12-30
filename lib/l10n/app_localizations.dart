import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_lt.dart';
import 'app_localizations_lv.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sa.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('lt'),
    Locale('lv'),
    Locale('nb'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('sa'),
    Locale('tr'),
    Locale('uk'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FocusFlow'**
  String get appTitle;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @pomodoro.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro'**
  String get pomodoro;

  /// No description provided for @agent.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get agent;

  /// No description provided for @noTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get noTasks;

  /// No description provided for @noTasksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + to create your first task'**
  String get noTasksSubtitle;

  /// No description provided for @createTask.
  ///
  /// In en, this message translates to:
  /// **'Create Task'**
  String get createTask;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get editTask;

  /// No description provided for @deleteTask.
  ///
  /// In en, this message translates to:
  /// **'Delete Task'**
  String get deleteTask;

  /// No description provided for @deleteTaskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this task?'**
  String get deleteTaskConfirm;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get priorityCritical;

  /// No description provided for @statusTodo.
  ///
  /// In en, this message translates to:
  /// **'To Do'**
  String get statusTodo;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get dueDate;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @subtasks.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get subtasks;

  /// No description provided for @addSubtask.
  ///
  /// In en, this message translates to:
  /// **'Add subtask'**
  String get addSubtask;

  /// No description provided for @estimatedPomodoros.
  ///
  /// In en, this message translates to:
  /// **'Estimated Pomodoros'**
  String get estimatedPomodoros;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search tasks...'**
  String get search;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @pomodoroWork.
  ///
  /// In en, this message translates to:
  /// **'Focus Time'**
  String get pomodoroWork;

  /// No description provided for @pomodoroShortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short Break'**
  String get pomodoroShortBreak;

  /// No description provided for @pomodoroLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Long Break'**
  String get pomodoroLongBreak;

  /// No description provided for @pomodoroStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get pomodoroStart;

  /// No description provided for @pomodoroPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pomodoroPause;

  /// No description provided for @pomodoroResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get pomodoroResume;

  /// No description provided for @pomodoroReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get pomodoroReset;

  /// No description provided for @pomodoroSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get pomodoroSkip;

  /// No description provided for @pomodoroSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get pomodoroSessions;

  /// No description provided for @pomodoroFocusTime.
  ///
  /// In en, this message translates to:
  /// **'Focus Time'**
  String get pomodoroFocusTime;

  /// No description provided for @pomodoroStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get pomodoroStreak;

  /// No description provided for @pomodoroSettings.
  ///
  /// In en, this message translates to:
  /// **'Timer Settings'**
  String get pomodoroSettings;

  /// No description provided for @workDuration.
  ///
  /// In en, this message translates to:
  /// **'Work Duration'**
  String get workDuration;

  /// No description provided for @shortBreakDuration.
  ///
  /// In en, this message translates to:
  /// **'Short Break'**
  String get shortBreakDuration;

  /// No description provided for @longBreakDuration.
  ///
  /// In en, this message translates to:
  /// **'Long Break'**
  String get longBreakDuration;

  /// No description provided for @sessionsBeforeLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Sessions Before Long Break'**
  String get sessionsBeforeLongBreak;

  /// No description provided for @autoStartBreaks.
  ///
  /// In en, this message translates to:
  /// **'Auto-start Breaks'**
  String get autoStartBreaks;

  /// No description provided for @autoStartWork.
  ///
  /// In en, this message translates to:
  /// **'Auto-start Work'**
  String get autoStartWork;

  /// No description provided for @chatPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Ask me anything...'**
  String get chatPlaceholder;

  /// No description provided for @chatSuggestionSchedule.
  ///
  /// In en, this message translates to:
  /// **'What\'s my schedule?'**
  String get chatSuggestionSchedule;

  /// No description provided for @chatSuggestionCreate.
  ///
  /// In en, this message translates to:
  /// **'Create a task'**
  String get chatSuggestionCreate;

  /// No description provided for @chatSuggestionFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus session'**
  String get chatSuggestionFocus;

  /// No description provided for @chatSuggestionSummary.
  ///
  /// In en, this message translates to:
  /// **'Summarize today'**
  String get chatSuggestionSummary;

  /// No description provided for @clearChat.
  ///
  /// In en, this message translates to:
  /// **'Clear Chat'**
  String get clearChat;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get error;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternet;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemLanguage;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @navFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get navFocus;

  /// No description provided for @navGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get navGoals;

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAdd;

  /// No description provided for @quickAddBar.
  ///
  /// In en, this message translates to:
  /// **'Quick add a task…'**
  String get quickAddBar;

  /// No description provided for @quickAddHint.
  ///
  /// In en, this message translates to:
  /// **'Call Jonas Friday 3pm, urgent'**
  String get quickAddHint;

  /// No description provided for @quickAddReadByAi.
  ///
  /// In en, this message translates to:
  /// **'Read by AI. Edit the text to try again.'**
  String get quickAddReadByAi;

  /// No description provided for @quickAddReadOffline.
  ///
  /// In en, this message translates to:
  /// **'Read offline. Edit the text to try again.'**
  String get quickAddReadOffline;

  /// No description provided for @quickAddRead.
  ///
  /// In en, this message translates to:
  /// **'Read it'**
  String get quickAddRead;

  /// No description provided for @addTask.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get addTask;

  /// No description provided for @taskSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the task.'**
  String get taskSaveFailed;

  /// No description provided for @taskAdded.
  ///
  /// In en, this message translates to:
  /// **'Added \"{title}\"'**
  String taskAdded(String title);

  /// No description provided for @taskSaved.
  ///
  /// In en, this message translates to:
  /// **'Task saved'**
  String get taskSaved;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New Task'**
  String get newTask;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleRequired;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String dueOn(String date);

  /// No description provided for @setDueDate.
  ///
  /// In en, this message translates to:
  /// **'Set due date'**
  String get setDueDate;

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add Tag'**
  String get addTag;

  /// No description provided for @tagName.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get tagName;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @deleteForeverMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be permanently deleted.'**
  String deleteForeverMessage(String title);

  /// No description provided for @deleteWithSubtasksMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" and all its sub-tasks will be permanently deleted.'**
  String deleteWithSubtasksMessage(String title);

  /// No description provided for @emptyTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing on your list'**
  String get emptyTasksTitle;

  /// No description provided for @emptyTasksBody.
  ///
  /// In en, this message translates to:
  /// **'Add a task, or find your goal steps under Goals. Steps show up here when they are due or scheduled today.'**
  String get emptyTasksBody;

  /// No description provided for @changeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get changeStatus;

  /// No description provided for @greetingNight.
  ///
  /// In en, this message translates to:
  /// **'Still up?'**
  String get greetingNight;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @focusing.
  ///
  /// In en, this message translates to:
  /// **'Focusing'**
  String get focusing;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @breakLabel.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get breakLabel;

  /// No description provided for @startFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get startFocus;

  /// No description provided for @doneToday.
  ///
  /// In en, this message translates to:
  /// **'{count} done today'**
  String doneToday(int count);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesShort(int count);

  /// No description provided for @niceWork.
  ///
  /// In en, this message translates to:
  /// **'Nice work'**
  String get niceWork;

  /// No description provided for @planMyDay.
  ///
  /// In en, this message translates to:
  /// **'Plan my day'**
  String get planMyDay;

  /// No description provided for @planMyDaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI fills your calendar'**
  String get planMyDaySubtitle;

  /// No description provided for @planMyDayPrompt.
  ///
  /// In en, this message translates to:
  /// **'Plan my day: schedule my open tasks into the calendar, most important first, with breaks.'**
  String get planMyDayPrompt;

  /// No description provided for @planWithAi.
  ///
  /// In en, this message translates to:
  /// **'Plan with AI'**
  String get planWithAi;

  /// No description provided for @planDatePrompt.
  ///
  /// In en, this message translates to:
  /// **'Plan {date}: schedule my open tasks into the calendar, most important first, with breaks.'**
  String planDatePrompt(String date);

  /// No description provided for @noTasksScheduled.
  ///
  /// In en, this message translates to:
  /// **'No tasks scheduled'**
  String get noTasksScheduled;

  /// No description provided for @skipBreak.
  ///
  /// In en, this message translates to:
  /// **'Skip Break'**
  String get skipBreak;

  /// No description provided for @newSession.
  ///
  /// In en, this message translates to:
  /// **'New Session'**
  String get newSession;

  /// No description provided for @selectTask.
  ///
  /// In en, this message translates to:
  /// **'Select a task'**
  String get selectTask;

  /// No description provided for @suggestBreakDown.
  ///
  /// In en, this message translates to:
  /// **'Break down a goal'**
  String get suggestBreakDown;

  /// No description provided for @suggestBreakDownPrompt.
  ///
  /// In en, this message translates to:
  /// **'Help me break a goal into steps. Ask me what the goal is.'**
  String get suggestBreakDownPrompt;

  /// No description provided for @suggestNow.
  ///
  /// In en, this message translates to:
  /// **'What should I do now?'**
  String get suggestNow;

  /// No description provided for @suggestNowPrompt.
  ///
  /// In en, this message translates to:
  /// **'Look at my tasks and calendar and tell me the one thing to do now.'**
  String get suggestNowPrompt;

  /// No description provided for @suggestProgress.
  ///
  /// In en, this message translates to:
  /// **'How am I doing?'**
  String get suggestProgress;

  /// No description provided for @suggestProgressPrompt.
  ///
  /// In en, this message translates to:
  /// **'Summarize my progress and what is overdue.'**
  String get suggestProgressPrompt;

  /// No description provided for @clearChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear this chat?'**
  String get clearChatTitle;

  /// No description provided for @clearChatBody.
  ///
  /// In en, this message translates to:
  /// **'Your tasks and saved memories are kept.'**
  String get clearChatBody;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @aiSettingsAndMemory.
  ///
  /// In en, this message translates to:
  /// **'AI settings and memory'**
  String get aiSettingsAndMemory;

  /// No description provided for @needApiKey.
  ///
  /// In en, this message translates to:
  /// **'Add an API key, or pick Ollama, to use the agent.'**
  String get needApiKey;

  /// No description provided for @needApiKeyPhone.
  ///
  /// In en, this message translates to:
  /// **'Add an API key to use the agent.'**
  String get needApiKeyPhone;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @chatWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'What are we doing?'**
  String get chatWelcomeTitle;

  /// No description provided for @chatWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'I can plan your day, break down goals, manage tasks and start the timer.'**
  String get chatWelcomeBody;

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Ask FocusFlow…'**
  String get chatHint;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @aiSettings.
  ///
  /// In en, this message translates to:
  /// **'AI settings'**
  String get aiSettings;

  /// No description provided for @provider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get provider;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @loadModels.
  ///
  /// In en, this message translates to:
  /// **'Load my models'**
  String get loadModels;

  /// No description provided for @customModel.
  ///
  /// In en, this message translates to:
  /// **'Custom model'**
  String get customModel;

  /// No description provided for @modelId.
  ///
  /// In en, this message translates to:
  /// **'Model ID'**
  String get modelId;

  /// No description provided for @typeModelId.
  ///
  /// In en, this message translates to:
  /// **'Type an ID'**
  String get typeModelId;

  /// No description provided for @noModels.
  ///
  /// In en, this message translates to:
  /// **'The provider returned no models.'**
  String get noModels;

  /// No description provided for @loadModelsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load models: {error}'**
  String loadModelsFailed(String error);

  /// No description provided for @getKey.
  ///
  /// In en, this message translates to:
  /// **'Get a key'**
  String get getKey;

  /// No description provided for @removeKey.
  ///
  /// In en, this message translates to:
  /// **'Remove key'**
  String get removeKey;

  /// No description provided for @apiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get apiKey;

  /// No description provided for @replaceKey.
  ///
  /// In en, this message translates to:
  /// **'Replace saved key'**
  String get replaceKey;

  /// No description provided for @providerApiKey.
  ///
  /// In en, this message translates to:
  /// **'{provider} API key'**
  String providerApiKey(String provider);

  /// No description provided for @runsLocally.
  ///
  /// In en, this message translates to:
  /// **'Runs on this computer, no key needed'**
  String get runsLocally;

  /// No description provided for @keySaved.
  ///
  /// In en, this message translates to:
  /// **'Key saved'**
  String get keySaved;

  /// No description provided for @noKeyYet.
  ///
  /// In en, this message translates to:
  /// **'No key yet'**
  String get noKeyYet;

  /// No description provided for @memory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get memory;

  /// No description provided for @memoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing remembered yet'**
  String get memoryEmpty;

  /// No description provided for @memoryHint.
  ///
  /// In en, this message translates to:
  /// **'Tell the agent how you work, e.g. \"I focus best before noon\".'**
  String get memoryHint;

  /// No description provided for @forget.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get forget;

  /// No description provided for @voiceInput.
  ///
  /// In en, this message translates to:
  /// **'Voice input'**
  String get voiceInput;

  /// No description provided for @voiceEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled with your Groq key'**
  String get voiceEnabled;

  /// No description provided for @voiceNeedsKey.
  ///
  /// In en, this message translates to:
  /// **'Add a free Groq key to dictate'**
  String get voiceNeedsKey;

  /// No description provided for @privacyNote.
  ///
  /// In en, this message translates to:
  /// **'Keys are kept in your system keychain. Your messages, tasks the agent looks up and remembered facts are sent to the selected provider.'**
  String get privacyNote;

  /// No description provided for @stopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get stopRecording;

  /// No description provided for @voiceError.
  ///
  /// In en, this message translates to:
  /// **'Voice error: {error}'**
  String voiceError(String error);

  /// No description provided for @micPermission.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission required'**
  String get micPermission;

  /// No description provided for @recordingNotFound.
  ///
  /// In en, this message translates to:
  /// **'Recording file not found'**
  String get recordingNotFound;

  /// No description provided for @recordingTooShort.
  ///
  /// In en, this message translates to:
  /// **'Recording too short. Speak longer.'**
  String get recordingTooShort;

  /// No description provided for @transcriptionError.
  ///
  /// In en, this message translates to:
  /// **'Transcription error: {error}'**
  String transcriptionError(String error);

  /// No description provided for @actListTasks.
  ///
  /// In en, this message translates to:
  /// **'Looked through your tasks'**
  String get actListTasks;

  /// No description provided for @actAddTask.
  ///
  /// In en, this message translates to:
  /// **'Add task: {title}'**
  String actAddTask(String title);

  /// No description provided for @actUpdateTask.
  ///
  /// In en, this message translates to:
  /// **'Update task: {title}'**
  String actUpdateTask(String title);

  /// No description provided for @actUpdateATask.
  ///
  /// In en, this message translates to:
  /// **'Update a task'**
  String get actUpdateATask;

  /// No description provided for @actDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{title}\"'**
  String actDeleted(String title);

  /// No description provided for @actDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"?'**
  String actDeleteConfirm(String title);

  /// No description provided for @actDeleteATask.
  ///
  /// In en, this message translates to:
  /// **'Delete a task?'**
  String get actDeleteATask;

  /// No description provided for @actCheckedDate.
  ///
  /// In en, this message translates to:
  /// **'Checked {date}'**
  String actCheckedDate(String date);

  /// No description provided for @actCheckedCalendar.
  ///
  /// In en, this message translates to:
  /// **'Checked the calendar'**
  String get actCheckedCalendar;

  /// No description provided for @actPlanDate.
  ///
  /// In en, this message translates to:
  /// **'Plan {date} · blocks: {count}'**
  String actPlanDate(int count, String date);

  /// No description provided for @actPlanDay.
  ///
  /// In en, this message translates to:
  /// **'Plan the day · blocks: {count}'**
  String actPlanDay(int count);

  /// No description provided for @actBreakDown.
  ///
  /// In en, this message translates to:
  /// **'Break down: {title}'**
  String actBreakDown(String title);

  /// No description provided for @actStartTimer.
  ///
  /// In en, this message translates to:
  /// **'Start focus timer'**
  String get actStartTimer;

  /// No description provided for @actProgress.
  ///
  /// In en, this message translates to:
  /// **'Checked your progress'**
  String get actProgress;

  /// No description provided for @actRemember.
  ///
  /// In en, this message translates to:
  /// **'Remember: {fact}'**
  String actRemember(String fact);

  /// No description provided for @actForget.
  ///
  /// In en, this message translates to:
  /// **'Forget a memory'**
  String get actForget;

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitled;

  /// No description provided for @taskDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'That task could not be deleted. It may already be gone.'**
  String get taskDeleteFailed;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as Done'**
  String get markDone;

  /// No description provided for @reopenTask.
  ///
  /// In en, this message translates to:
  /// **'Reopen Task'**
  String get reopenTask;

  /// No description provided for @editInTasks.
  ///
  /// In en, this message translates to:
  /// **'Edit in Tasks'**
  String get editInTasks;

  /// No description provided for @deleteGoal.
  ///
  /// In en, this message translates to:
  /// **'Delete Goal'**
  String get deleteGoal;

  /// No description provided for @removeTask.
  ///
  /// In en, this message translates to:
  /// **'Remove Task'**
  String get removeTask;

  /// No description provided for @deleteGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete goal?'**
  String get deleteGoalTitle;

  /// No description provided for @removeTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove task?'**
  String get removeTaskTitle;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @taskName.
  ///
  /// In en, this message translates to:
  /// **'Task name'**
  String get taskName;

  /// No description provided for @completedOf.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} completed'**
  String completedOf(int completed, int total);

  /// No description provided for @task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get task;

  /// No description provided for @breakDownWithAi.
  ///
  /// In en, this message translates to:
  /// **'Break down with AI'**
  String get breakDownWithAi;

  /// No description provided for @goalQuestion.
  ///
  /// In en, this message translates to:
  /// **'What do you want to achieve?'**
  String get goalQuestion;

  /// No description provided for @goalHint.
  ///
  /// In en, this message translates to:
  /// **'Release my EP by March'**
  String get goalHint;

  /// No description provided for @breakDown.
  ///
  /// In en, this message translates to:
  /// **'Break down'**
  String get breakDown;

  /// No description provided for @breakDownPrompt.
  ///
  /// In en, this message translates to:
  /// **'Create a goal and break it into concrete steps with priorities and Pomodoro estimates: {goal}'**
  String breakDownPrompt(String goal);

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get newGoal;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @createGoal.
  ///
  /// In en, this message translates to:
  /// **'Create Goal'**
  String get createGoal;

  /// No description provided for @goalsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Chart your path'**
  String get goalsEmptyTitle;

  /// No description provided for @goalsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create a goal, break it into tasks.\nWatch your constellation light up.'**
  String get goalsEmptyBody;

  /// No description provided for @treeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to expand/collapse  •  Long press for actions  •  Drag to move'**
  String get treeHint;

  /// No description provided for @errTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Check your connection and try again.'**
  String get errTimeout;

  /// No description provided for @errUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your internet connection (or that Ollama is running).'**
  String get errUnreachable;

  /// No description provided for @errUnreachablePhone.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your internet connection.'**
  String get errUnreachablePhone;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error: {error}'**
  String errNetwork(String error);

  /// No description provided for @errKeyRejected.
  ///
  /// In en, this message translates to:
  /// **'The API key was rejected ({status}): {detail}'**
  String errKeyRejected(String detail, int status);

  /// No description provided for @errModelNotFound.
  ///
  /// In en, this message translates to:
  /// **'Model or endpoint not found: {detail}\nPick another model in AI settings.'**
  String errModelNotFound(String detail);

  /// No description provided for @errRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Rate limit or quota reached: {detail}'**
  String errRateLimit(String detail);

  /// No description provided for @errNoKey.
  ///
  /// In en, this message translates to:
  /// **'No {provider} API key yet. Add one in AI settings.'**
  String errNoKey(String provider);

  /// No description provided for @errVoiceNoKey.
  ///
  /// In en, this message translates to:
  /// **'Add your free Groq API key in AI settings to use voice input. Get one at console.groq.com/keys'**
  String get errVoiceNoKey;

  /// No description provided for @errNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'No speech detected. Try again.'**
  String get errNoSpeech;

  /// No description provided for @errVoiceKey.
  ///
  /// In en, this message translates to:
  /// **'Invalid Groq API key. Check AI settings.'**
  String get errVoiceKey;

  /// No description provided for @errTranscription.
  ///
  /// In en, this message translates to:
  /// **'Transcription failed. Check your connection.'**
  String get errTranscription;

  /// No description provided for @timerFocusDone.
  ///
  /// In en, this message translates to:
  /// **'Focus session complete'**
  String get timerFocusDone;

  /// No description provided for @timerBreakDone.
  ///
  /// In en, this message translates to:
  /// **'Break is over'**
  String get timerBreakDone;

  /// No description provided for @reportReply.
  ///
  /// In en, this message translates to:
  /// **'Report reply'**
  String get reportReply;

  /// No description provided for @reportBody.
  ///
  /// In en, this message translates to:
  /// **'The developer receives this reply, the model\'s name and your note. Nothing else is sent.'**
  String get reportBody;

  /// No description provided for @reportNote.
  ///
  /// In en, this message translates to:
  /// **'What is wrong? (optional)'**
  String get reportNote;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent. Thank you.'**
  String get reportSent;

  /// No description provided for @reportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the report. Try again.'**
  String get reportFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'de',
        'en',
        'es',
        'fr',
        'hi',
        'it',
        'ja',
        'ko',
        'lt',
        'lv',
        'nb',
        'nl',
        'pl',
        'pt',
        'ru',
        'sa',
        'tr',
        'uk',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'lt':
      return AppLocalizationsLt();
    case 'lv':
      return AppLocalizationsLv();
    case 'nb':
      return AppLocalizationsNb();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'sa':
      return AppLocalizationsSa();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}

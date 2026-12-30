// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => 'Aufgaben';

  @override
  String get calendar => 'Kalender';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => 'Assistent';

  @override
  String get noTasks => 'Noch keine Aufgaben';

  @override
  String get noTasksSubtitle =>
      'Tippe auf +, um deine erste Aufgabe zu erstellen';

  @override
  String get createTask => 'Aufgabe erstellen';

  @override
  String get editTask => 'Aufgabe bearbeiten';

  @override
  String get deleteTask => 'Aufgabe löschen';

  @override
  String get deleteTaskConfirm =>
      'Bist du sicher, dass du diese Aufgabe löschen möchtest?';

  @override
  String get title => 'Titel';

  @override
  String get description => 'Beschreibung';

  @override
  String get priority => 'Priorität';

  @override
  String get priorityLow => 'Niedrig';

  @override
  String get priorityMedium => 'Mittel';

  @override
  String get priorityHigh => 'Hoch';

  @override
  String get priorityCritical => 'Kritisch';

  @override
  String get statusTodo => 'Zu erledigen';

  @override
  String get statusInProgress => 'In Bearbeitung';

  @override
  String get statusDone => 'Erledigt';

  @override
  String get dueDate => 'Fälligkeitsdatum';

  @override
  String get tags => 'Tags';

  @override
  String get subtasks => 'Unteraufgaben';

  @override
  String get addSubtask => 'Unteraufgabe hinzufügen';

  @override
  String get estimatedPomodoros => 'Geschätzte Pomodoros';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get search => 'Aufgaben suchen...';

  @override
  String get all => 'Alle';

  @override
  String get today => 'Heute';

  @override
  String get tomorrow => 'Morgen';

  @override
  String get overdue => 'Überfällig';

  @override
  String get pomodoroWork => 'Fokuszeit';

  @override
  String get pomodoroShortBreak => 'Kurze Pause';

  @override
  String get pomodoroLongBreak => 'Lange Pause';

  @override
  String get pomodoroStart => 'Starten';

  @override
  String get pomodoroPause => 'Pause';

  @override
  String get pomodoroResume => 'Fortsetzen';

  @override
  String get pomodoroReset => 'Zurücksetzen';

  @override
  String get pomodoroSkip => 'Überspringen';

  @override
  String get pomodoroSessions => 'Sitzungen';

  @override
  String get pomodoroFocusTime => 'Fokuszeit';

  @override
  String get pomodoroStreak => 'Serie';

  @override
  String get pomodoroSettings => 'Timer-Einstellungen';

  @override
  String get workDuration => 'Arbeitsdauer';

  @override
  String get shortBreakDuration => 'Kurze Pause';

  @override
  String get longBreakDuration => 'Lange Pause';

  @override
  String get sessionsBeforeLongBreak => 'Sitzungen vor der langen Pause';

  @override
  String get autoStartBreaks => 'Pausen automatisch starten';

  @override
  String get autoStartWork => 'Arbeit automatisch starten';

  @override
  String get chatPlaceholder => 'Frag mich etwas...';

  @override
  String get chatSuggestionSchedule => 'Was steht heute an?';

  @override
  String get chatSuggestionCreate => 'Aufgabe erstellen';

  @override
  String get chatSuggestionFocus => 'Fokus-Sitzung starten';

  @override
  String get chatSuggestionSummary => 'Tagesübersicht';

  @override
  String get clearChat => 'Chat löschen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get error => 'Etwas ist schiefgelaufen';

  @override
  String get noInternet => 'Keine Internetverbindung';

  @override
  String get month => 'Monat';

  @override
  String get week => 'Woche';

  @override
  String get day => 'Tag';

  @override
  String get language => 'Sprache';

  @override
  String get systemLanguage => 'Systemsprache';

  @override
  String get theme => 'Design';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get navFocus => 'Fokus';

  @override
  String get navGoals => 'Ziele';

  @override
  String get quickAdd => 'Schnell hinzufügen';

  @override
  String get quickAddBar => 'Aufgabe schnell hinzufügen…';

  @override
  String get quickAddHint => 'Jonas anrufen Freitag 15 Uhr, dringend';

  @override
  String get quickAddReadByAi =>
      'Von der KI gelesen. Ändere den Text, um es erneut zu versuchen.';

  @override
  String get quickAddReadOffline =>
      'Offline gelesen. Ändere den Text, um es erneut zu versuchen.';

  @override
  String get quickAddRead => 'Lesen';

  @override
  String get addTask => 'Aufgabe hinzufügen';

  @override
  String get taskSaveFailed => 'Die Aufgabe konnte nicht gespeichert werden.';

  @override
  String taskAdded(String title) {
    return '„$title“ hinzugefügt';
  }

  @override
  String get taskSaved => 'Aufgabe gespeichert';

  @override
  String get newTask => 'Neue Aufgabe';

  @override
  String get titleRequired => 'Titel ist erforderlich';

  @override
  String get status => 'Status';

  @override
  String dueOn(String date) {
    return 'Fällig: $date';
  }

  @override
  String get setDueDate => 'Fälligkeitsdatum festlegen';

  @override
  String get addTag => 'Tag hinzufügen';

  @override
  String get tagName => 'Tag-Name';

  @override
  String get add => 'Hinzufügen';

  @override
  String get saveChanges => 'Änderungen speichern';

  @override
  String deleteForeverMessage(String title) {
    return '„$title“ wird endgültig gelöscht.';
  }

  @override
  String deleteWithSubtasksMessage(String title) {
    return '„$title“ und alle Unteraufgaben werden endgültig gelöscht.';
  }

  @override
  String get emptyTasksTitle => 'Deine Liste ist leer';

  @override
  String get emptyTasksBody =>
      'Füge eine Aufgabe hinzu oder sieh dir die Schritte unter „Ziele“ an. Schritte erscheinen hier, wenn sie heute fällig oder geplant sind.';

  @override
  String get changeStatus => 'Status ändern';

  @override
  String get greetingNight => 'Noch wach?';

  @override
  String get greetingMorning => 'Guten Morgen';

  @override
  String get greetingAfternoon => 'Guten Tag';

  @override
  String get greetingEvening => 'Guten Abend';

  @override
  String get focusing => 'Im Fokus';

  @override
  String get paused => 'Pausiert';

  @override
  String get breakLabel => 'Pause';

  @override
  String get startFocus => 'Fokus starten';

  @override
  String doneToday(int count) {
    return '$count heute erledigt';
  }

  @override
  String minutesShort(int count) {
    return '$count Min.';
  }

  @override
  String get niceWork => 'Gut gemacht';

  @override
  String get planMyDay => 'Tag planen';

  @override
  String get planMyDaySubtitle => 'KI füllt deinen Kalender';

  @override
  String get planMyDayPrompt =>
      'Plane meinen Tag: Trage meine offenen Aufgaben in den Kalender ein, die wichtigsten zuerst, mit Pausen.';

  @override
  String get planWithAi => 'Mit KI planen';

  @override
  String planDatePrompt(String date) {
    return 'Plane $date: Trage meine offenen Aufgaben in den Kalender ein, die wichtigsten zuerst, mit Pausen.';
  }

  @override
  String get noTasksScheduled => 'Keine Aufgaben geplant';

  @override
  String get skipBreak => 'Pause überspringen';

  @override
  String get newSession => 'Neue Sitzung';

  @override
  String get selectTask => 'Aufgabe auswählen';

  @override
  String get suggestBreakDown => 'Ein Ziel aufteilen';

  @override
  String get suggestBreakDownPrompt =>
      'Hilf mir, ein Ziel in Schritte aufzuteilen. Frag mich, was das Ziel ist.';

  @override
  String get suggestNow => 'Was soll ich jetzt tun?';

  @override
  String get suggestNowPrompt =>
      'Sieh dir meine Aufgaben und meinen Kalender an und nenne mir die eine Sache, die ich jetzt tun soll.';

  @override
  String get suggestProgress => 'Wie läuft es bei mir?';

  @override
  String get suggestProgressPrompt =>
      'Fasse meinen Fortschritt zusammen und was überfällig ist.';

  @override
  String get clearChatTitle => 'Diesen Chat leeren?';

  @override
  String get clearChatBody =>
      'Deine Aufgaben und gespeicherten Erinnerungen bleiben erhalten.';

  @override
  String get clear => 'Leeren';

  @override
  String get aiSettingsAndMemory => 'KI-Einstellungen und Gedächtnis';

  @override
  String get needApiKey =>
      'Füge einen API-Schlüssel hinzu oder wähle Ollama, um den Assistenten zu nutzen.';

  @override
  String get needApiKeyPhone =>
      'Füge einen API-Schlüssel hinzu, um den Assistenten zu nutzen.';

  @override
  String get settings => 'Einstellungen';

  @override
  String get chatWelcomeTitle => 'Was machen wir?';

  @override
  String get chatWelcomeBody =>
      'Ich kann deinen Tag planen, Ziele aufteilen, Aufgaben verwalten und den Timer starten.';

  @override
  String get chatHint => 'Frag FocusFlow…';

  @override
  String get stop => 'Stopp';

  @override
  String get send => 'Senden';

  @override
  String get aiSettings => 'KI-Einstellungen';

  @override
  String get provider => 'Anbieter';

  @override
  String get model => 'Modell';

  @override
  String get loadModels => 'Meine Modelle laden';

  @override
  String get customModel => 'Eigenes Modell';

  @override
  String get modelId => 'Modell-ID';

  @override
  String get typeModelId => 'ID eingeben';

  @override
  String get noModels => 'Der Anbieter hat keine Modelle zurückgegeben.';

  @override
  String loadModelsFailed(String error) {
    return 'Modelle konnten nicht geladen werden: $error';
  }

  @override
  String get getKey => 'Schlüssel holen';

  @override
  String get removeKey => 'Schlüssel entfernen';

  @override
  String get apiKey => 'API-Schlüssel';

  @override
  String get replaceKey => 'Gespeicherten Schlüssel ersetzen';

  @override
  String providerApiKey(String provider) {
    return 'API-Schlüssel für $provider';
  }

  @override
  String get runsLocally => 'Läuft auf diesem Computer, kein Schlüssel nötig';

  @override
  String get keySaved => 'Schlüssel gespeichert';

  @override
  String get noKeyYet => 'Noch kein Schlüssel';

  @override
  String get memory => 'Gedächtnis';

  @override
  String get memoryEmpty => 'Noch nichts gemerkt';

  @override
  String get memoryHint =>
      'Erzähl dem Assistenten, wie du arbeitest, z. B. „Vormittags kann ich mich am besten konzentrieren“.';

  @override
  String get forget => 'Vergessen';

  @override
  String get voiceInput => 'Spracheingabe';

  @override
  String get voiceEnabled => 'Mit deinem Groq-Schlüssel aktiviert';

  @override
  String get voiceNeedsKey =>
      'Füge einen kostenlosen Groq-Schlüssel hinzu, um zu diktieren';

  @override
  String get privacyNote =>
      'Schlüssel werden im Schlüsselbund deines Systems gespeichert. Deine Nachrichten, vom Assistenten abgerufene Aufgaben und gemerkte Fakten werden an den gewählten Anbieter gesendet.';

  @override
  String get stopRecording => 'Aufnahme stoppen';

  @override
  String voiceError(String error) {
    return 'Sprachfehler: $error';
  }

  @override
  String get micPermission => 'Mikrofonberechtigung erforderlich';

  @override
  String get recordingNotFound => 'Aufnahmedatei nicht gefunden';

  @override
  String get recordingTooShort => 'Aufnahme zu kurz. Sprich länger.';

  @override
  String transcriptionError(String error) {
    return 'Transkriptionsfehler: $error';
  }

  @override
  String get actListTasks => 'Deine Aufgaben durchgesehen';

  @override
  String actAddTask(String title) {
    return 'Aufgabe hinzufügen: $title';
  }

  @override
  String actUpdateTask(String title) {
    return 'Aufgabe aktualisieren: $title';
  }

  @override
  String get actUpdateATask => 'Eine Aufgabe aktualisieren';

  @override
  String actDeleted(String title) {
    return '„$title“ gelöscht';
  }

  @override
  String actDeleteConfirm(String title) {
    return '„$title“ löschen?';
  }

  @override
  String get actDeleteATask => 'Eine Aufgabe löschen?';

  @override
  String actCheckedDate(String date) {
    return '$date geprüft';
  }

  @override
  String get actCheckedCalendar => 'Kalender geprüft';

  @override
  String actPlanDate(int count, String date) {
    return 'Plan $date · Blöcke: $count';
  }

  @override
  String actPlanDay(int count) {
    return 'Tagesplan · Blöcke: $count';
  }

  @override
  String actBreakDown(String title) {
    return 'Aufteilen: $title';
  }

  @override
  String get actStartTimer => 'Fokus-Timer starten';

  @override
  String get actProgress => 'Deinen Fortschritt geprüft';

  @override
  String actRemember(String fact) {
    return 'Merken: $fact';
  }

  @override
  String get actForget => 'Eine Erinnerung vergessen';

  @override
  String get untitled => 'Ohne Titel';

  @override
  String get taskDeleteFailed =>
      'Die Aufgabe konnte nicht gelöscht werden. Vielleicht existiert sie nicht mehr.';

  @override
  String get goal => 'Ziel';

  @override
  String get markDone => 'Als erledigt markieren';

  @override
  String get reopenTask => 'Aufgabe wieder öffnen';

  @override
  String get editInTasks => 'In Aufgaben bearbeiten';

  @override
  String get deleteGoal => 'Ziel löschen';

  @override
  String get removeTask => 'Aufgabe entfernen';

  @override
  String get deleteGoalTitle => 'Ziel löschen?';

  @override
  String get removeTaskTitle => 'Aufgabe entfernen?';

  @override
  String get remove => 'Entfernen';

  @override
  String get taskName => 'Aufgabenname';

  @override
  String completedOf(int completed, int total) {
    return '$completed von $total erledigt';
  }

  @override
  String get task => 'Aufgabe';

  @override
  String get breakDownWithAi => 'Mit KI aufteilen';

  @override
  String get goalQuestion => 'Was möchtest du erreichen?';

  @override
  String get goalHint => 'Meine EP bis März veröffentlichen';

  @override
  String get breakDown => 'Aufteilen';

  @override
  String breakDownPrompt(String goal) {
    return 'Erstelle ein Ziel und teile es in konkrete Schritte mit Prioritäten und Pomodoro-Schätzungen auf: $goal';
  }

  @override
  String get newGoal => 'Neues Ziel';

  @override
  String get descriptionOptional => 'Beschreibung (optional)';

  @override
  String get create => 'Erstellen';

  @override
  String get createGoal => 'Ziel erstellen';

  @override
  String get goalsEmptyTitle => 'Zeichne deinen Weg';

  @override
  String get goalsEmptyBody =>
      'Erstelle ein Ziel und teile es in Aufgaben auf.\nSieh zu, wie dein Sternbild aufleuchtet.';

  @override
  String get treeHint =>
      'Tippen zum Auf-/Zuklappen  •  Halten für Aktionen  •  Ziehen zum Bewegen';

  @override
  String get errTimeout =>
      'Zeitüberschreitung der Anfrage. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get errUnreachable =>
      'Server nicht erreichbar. Prüfe deine Internetverbindung (oder ob Ollama läuft).';

  @override
  String get errUnreachablePhone =>
      'Server nicht erreichbar. Prüfe deine Internetverbindung.';

  @override
  String errNetwork(String error) {
    return 'Netzwerkfehler: $error';
  }

  @override
  String errKeyRejected(String detail, int status) {
    return 'Der API-Schlüssel wurde abgelehnt ($status): $detail';
  }

  @override
  String errModelNotFound(String detail) {
    return 'Modell oder Endpunkt nicht gefunden: $detail\nWähle in den KI-Einstellungen ein anderes Modell.';
  }

  @override
  String errRateLimit(String detail) {
    return 'Anfragelimit oder Kontingent erreicht: $detail';
  }

  @override
  String errNoKey(String provider) {
    return 'Noch kein API-Schlüssel für $provider. Füge ihn in den KI-Einstellungen hinzu.';
  }

  @override
  String get errVoiceNoKey =>
      'Füge in den KI-Einstellungen deinen kostenlosen Groq-API-Schlüssel hinzu, um die Spracheingabe zu nutzen. Erhältlich unter console.groq.com/keys';

  @override
  String get errNoSpeech => 'Keine Sprache erkannt. Versuche es erneut.';

  @override
  String get errVoiceKey =>
      'Ungültiger Groq-API-Schlüssel. Prüfe die KI-Einstellungen.';

  @override
  String get errTranscription =>
      'Transkription fehlgeschlagen. Prüfe deine Verbindung.';

  @override
  String get timerFocusDone => 'Fokus-Sitzung abgeschlossen';

  @override
  String get timerBreakDone => 'Die Pause ist vorbei';

  @override
  String get reportReply => 'Antwort melden';

  @override
  String get reportBody =>
      'Der Entwickler erhält diese Antwort, den Namen des Modells und deine Notiz. Sonst wird nichts gesendet.';

  @override
  String get reportNote => 'Was stimmt nicht? (optional)';

  @override
  String get reportSent => 'Meldung gesendet. Danke.';

  @override
  String get reportFailed =>
      'Die Meldung konnte nicht gesendet werden. Versuche es erneut.';
}

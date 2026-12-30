// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => 'Taken';

  @override
  String get calendar => 'Kalender';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => 'Assistent';

  @override
  String get noTasks => 'Nog geen taken';

  @override
  String get noTasksSubtitle => 'Tik op + om je eerste taak aan te maken';

  @override
  String get createTask => 'Taak aanmaken';

  @override
  String get editTask => 'Taak bewerken';

  @override
  String get deleteTask => 'Taak verwijderen';

  @override
  String get deleteTaskConfirm =>
      'Weet je zeker dat je deze taak wilt verwijderen?';

  @override
  String get title => 'Titel';

  @override
  String get description => 'Beschrijving';

  @override
  String get priority => 'Prioriteit';

  @override
  String get priorityLow => 'Laag';

  @override
  String get priorityMedium => 'Gemiddeld';

  @override
  String get priorityHigh => 'Hoog';

  @override
  String get priorityCritical => 'Kritiek';

  @override
  String get statusTodo => 'Te doen';

  @override
  String get statusInProgress => 'Bezig';

  @override
  String get statusDone => 'Klaar';

  @override
  String get dueDate => 'Deadline';

  @override
  String get tags => 'Tags';

  @override
  String get subtasks => 'Subtaken';

  @override
  String get addSubtask => 'Subtaak toevoegen';

  @override
  String get estimatedPomodoros => 'Geschatte Pomodoro\'s';

  @override
  String get save => 'Opslaan';

  @override
  String get cancel => 'Annuleren';

  @override
  String get delete => 'Verwijderen';

  @override
  String get search => 'Taken zoeken...';

  @override
  String get all => 'Alles';

  @override
  String get today => 'Vandaag';

  @override
  String get tomorrow => 'Morgen';

  @override
  String get overdue => 'Te laat';

  @override
  String get pomodoroWork => 'Focustijd';

  @override
  String get pomodoroShortBreak => 'Korte pauze';

  @override
  String get pomodoroLongBreak => 'Lange pauze';

  @override
  String get pomodoroStart => 'Start';

  @override
  String get pomodoroPause => 'Pauzeer';

  @override
  String get pomodoroResume => 'Hervat';

  @override
  String get pomodoroReset => 'Reset';

  @override
  String get pomodoroSkip => 'Overslaan';

  @override
  String get pomodoroSessions => 'Sessies';

  @override
  String get pomodoroFocusTime => 'Focustijd';

  @override
  String get pomodoroStreak => 'Reeks';

  @override
  String get pomodoroSettings => 'Timerinstellingen';

  @override
  String get workDuration => 'Werkduur';

  @override
  String get shortBreakDuration => 'Korte pauze';

  @override
  String get longBreakDuration => 'Lange pauze';

  @override
  String get sessionsBeforeLongBreak => 'Sessies voor lange pauze';

  @override
  String get autoStartBreaks => 'Pauzes automatisch starten';

  @override
  String get autoStartWork => 'Werk automatisch starten';

  @override
  String get chatPlaceholder => 'Vraag me iets...';

  @override
  String get chatSuggestionSchedule => 'Wat staat er op mijn planning?';

  @override
  String get chatSuggestionCreate => 'Maak een taak aan';

  @override
  String get chatSuggestionFocus => 'Start focussessie';

  @override
  String get chatSuggestionSummary => 'Samenvatting van vandaag';

  @override
  String get clearChat => 'Chat wissen';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get error => 'Er is iets misgegaan';

  @override
  String get noInternet => 'Geen internetverbinding';

  @override
  String get month => 'Maand';

  @override
  String get week => 'Week';

  @override
  String get day => 'Dag';

  @override
  String get language => 'Taal';

  @override
  String get systemLanguage => 'Systeemtaal';

  @override
  String get theme => 'Thema';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get navFocus => 'Focus';

  @override
  String get navGoals => 'Doelen';

  @override
  String get quickAdd => 'Snel toevoegen';

  @override
  String get quickAddBar => 'Snel een taak toevoegen…';

  @override
  String get quickAddHint => 'Jonas bellen vrijdag 15:00, dringend';

  @override
  String get quickAddReadByAi =>
      'Gelezen door AI. Pas de tekst aan om het opnieuw te proberen.';

  @override
  String get quickAddReadOffline =>
      'Offline gelezen. Pas de tekst aan om het opnieuw te proberen.';

  @override
  String get quickAddRead => 'Lezen';

  @override
  String get addTask => 'Taak toevoegen';

  @override
  String get taskSaveFailed => 'Kan de taak niet opslaan.';

  @override
  String taskAdded(String title) {
    return '\"$title\" toegevoegd';
  }

  @override
  String get taskSaved => 'Taak opgeslagen';

  @override
  String get newTask => 'Nieuwe taak';

  @override
  String get titleRequired => 'Titel is verplicht';

  @override
  String get status => 'Status';

  @override
  String dueOn(String date) {
    return 'Deadline: $date';
  }

  @override
  String get setDueDate => 'Deadline instellen';

  @override
  String get addTag => 'Tag toevoegen';

  @override
  String get tagName => 'Tagnaam';

  @override
  String get add => 'Toevoegen';

  @override
  String get saveChanges => 'Wijzigingen opslaan';

  @override
  String deleteForeverMessage(String title) {
    return '\"$title\" wordt definitief verwijderd.';
  }

  @override
  String deleteWithSubtasksMessage(String title) {
    return '\"$title\" en alle subtaken worden definitief verwijderd.';
  }

  @override
  String get emptyTasksTitle => 'Niets op je lijst';

  @override
  String get emptyTasksBody =>
      'Voeg een taak toe of bekijk de stappen van je doelen onder Doelen. Stappen verschijnen hier wanneer ze vandaag gepland staan of af moeten.';

  @override
  String get changeStatus => 'Status wijzigen';

  @override
  String get greetingNight => 'Nog wakker?';

  @override
  String get greetingMorning => 'Goedemorgen';

  @override
  String get greetingAfternoon => 'Goedemiddag';

  @override
  String get greetingEvening => 'Goedenavond';

  @override
  String get focusing => 'Aan het focussen';

  @override
  String get paused => 'Gepauzeerd';

  @override
  String get breakLabel => 'Pauze';

  @override
  String get startFocus => 'Start focus';

  @override
  String doneToday(int count) {
    return '$count klaar vandaag';
  }

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get niceWork => 'Goed gedaan';

  @override
  String get planMyDay => 'Plan mijn dag';

  @override
  String get planMyDaySubtitle => 'AI vult je agenda';

  @override
  String get planMyDayPrompt =>
      'Plan mijn dag: zet mijn openstaande taken in de agenda, de belangrijkste eerst, met pauzes.';

  @override
  String get planWithAi => 'Plannen met AI';

  @override
  String planDatePrompt(String date) {
    return 'Plan $date: zet mijn openstaande taken in de agenda, de belangrijkste eerst, met pauzes.';
  }

  @override
  String get noTasksScheduled => 'Geen taken gepland';

  @override
  String get skipBreak => 'Pauze overslaan';

  @override
  String get newSession => 'Nieuwe sessie';

  @override
  String get selectTask => 'Kies een taak';

  @override
  String get suggestBreakDown => 'Een doel opsplitsen';

  @override
  String get suggestBreakDownPrompt =>
      'Help me een doel in stappen op te splitsen. Vraag me wat het doel is.';

  @override
  String get suggestNow => 'Wat moet ik nu doen?';

  @override
  String get suggestNowPrompt =>
      'Bekijk mijn taken en agenda en vertel me het ene ding dat ik nu moet doen.';

  @override
  String get suggestProgress => 'Hoe gaat het met me?';

  @override
  String get suggestProgressPrompt =>
      'Vat mijn voortgang samen en vertel wat te laat is.';

  @override
  String get clearChatTitle => 'Deze chat wissen?';

  @override
  String get clearChatBody =>
      'Je taken en opgeslagen herinneringen blijven bewaard.';

  @override
  String get clear => 'Wissen';

  @override
  String get aiSettingsAndMemory => 'AI-instellingen en geheugen';

  @override
  String get needApiKey =>
      'Voeg een API-sleutel toe of kies Ollama om de assistent te gebruiken.';

  @override
  String get needApiKeyPhone =>
      'Voeg een API-sleutel toe om de assistent te gebruiken.';

  @override
  String get settings => 'Instellingen';

  @override
  String get chatWelcomeTitle => 'Wat gaan we doen?';

  @override
  String get chatWelcomeBody =>
      'Ik kan je dag plannen, doelen opsplitsen, taken beheren en de timer starten.';

  @override
  String get chatHint => 'Vraag FocusFlow…';

  @override
  String get stop => 'Stop';

  @override
  String get send => 'Versturen';

  @override
  String get aiSettings => 'AI-instellingen';

  @override
  String get provider => 'Aanbieder';

  @override
  String get model => 'Model';

  @override
  String get loadModels => 'Mijn modellen laden';

  @override
  String get customModel => 'Aangepast model';

  @override
  String get modelId => 'Model-ID';

  @override
  String get typeModelId => 'ID invoeren';

  @override
  String get noModels => 'De aanbieder gaf geen modellen terug.';

  @override
  String loadModelsFailed(String error) {
    return 'Kan modellen niet laden: $error';
  }

  @override
  String get getKey => 'Sleutel ophalen';

  @override
  String get removeKey => 'Sleutel verwijderen';

  @override
  String get apiKey => 'API-sleutel';

  @override
  String get replaceKey => 'Opgeslagen sleutel vervangen';

  @override
  String providerApiKey(String provider) {
    return 'API-sleutel voor $provider';
  }

  @override
  String get runsLocally => 'Draait op deze computer, geen sleutel nodig';

  @override
  String get keySaved => 'Sleutel opgeslagen';

  @override
  String get noKeyYet => 'Nog geen sleutel';

  @override
  String get memory => 'Geheugen';

  @override
  String get memoryEmpty => 'Nog niets onthouden';

  @override
  String get memoryHint =>
      'Vertel de assistent hoe je werkt, bijv. \"Ik focus het best voor de middag\".';

  @override
  String get forget => 'Vergeten';

  @override
  String get voiceInput => 'Spraakinvoer';

  @override
  String get voiceEnabled => 'Ingeschakeld met je Groq-sleutel';

  @override
  String get voiceNeedsKey => 'Voeg een gratis Groq-sleutel toe om te dicteren';

  @override
  String get privacyNote =>
      'Sleutels worden bewaard in de sleutelhanger van je systeem. Je berichten, taken die de assistent opzoekt en onthouden feiten worden naar de gekozen aanbieder gestuurd.';

  @override
  String get stopRecording => 'Opname stoppen';

  @override
  String voiceError(String error) {
    return 'Spraakfout: $error';
  }

  @override
  String get micPermission => 'Microfoontoestemming vereist';

  @override
  String get recordingNotFound => 'Opnamebestand niet gevonden';

  @override
  String get recordingTooShort => 'Opname te kort. Spreek langer.';

  @override
  String transcriptionError(String error) {
    return 'Transcriptiefout: $error';
  }

  @override
  String get actListTasks => 'Je taken bekeken';

  @override
  String actAddTask(String title) {
    return 'Taak toevoegen: $title';
  }

  @override
  String actUpdateTask(String title) {
    return 'Taak bijwerken: $title';
  }

  @override
  String get actUpdateATask => 'Een taak bijwerken';

  @override
  String actDeleted(String title) {
    return '\"$title\" verwijderd';
  }

  @override
  String actDeleteConfirm(String title) {
    return '\"$title\" verwijderen?';
  }

  @override
  String get actDeleteATask => 'Een taak verwijderen?';

  @override
  String actCheckedDate(String date) {
    return '$date bekeken';
  }

  @override
  String get actCheckedCalendar => 'Agenda bekeken';

  @override
  String actPlanDate(int count, String date) {
    return 'Planning $date · blokken: $count';
  }

  @override
  String actPlanDay(int count) {
    return 'Dagplanning · blokken: $count';
  }

  @override
  String actBreakDown(String title) {
    return 'Opsplitsen: $title';
  }

  @override
  String get actStartTimer => 'Focustimer starten';

  @override
  String get actProgress => 'Je voortgang bekeken';

  @override
  String actRemember(String fact) {
    return 'Onthouden: $fact';
  }

  @override
  String get actForget => 'Een herinnering vergeten';

  @override
  String get untitled => 'Naamloos';

  @override
  String get taskDeleteFailed =>
      'Die taak kon niet worden verwijderd. Misschien is hij al weg.';

  @override
  String get goal => 'Doel';

  @override
  String get markDone => 'Markeren als klaar';

  @override
  String get reopenTask => 'Taak heropenen';

  @override
  String get editInTasks => 'Bewerken in Taken';

  @override
  String get deleteGoal => 'Doel verwijderen';

  @override
  String get removeTask => 'Taak verwijderen';

  @override
  String get deleteGoalTitle => 'Doel verwijderen?';

  @override
  String get removeTaskTitle => 'Taak verwijderen?';

  @override
  String get remove => 'Verwijderen';

  @override
  String get taskName => 'Taaknaam';

  @override
  String completedOf(int completed, int total) {
    return '$completed van $total voltooid';
  }

  @override
  String get task => 'Taak';

  @override
  String get breakDownWithAi => 'Opsplitsen met AI';

  @override
  String get goalQuestion => 'Wat wil je bereiken?';

  @override
  String get goalHint => 'Mijn EP uitbrengen vóór maart';

  @override
  String get breakDown => 'Opsplitsen';

  @override
  String breakDownPrompt(String goal) {
    return 'Maak een doel aan en splits het op in concrete stappen met prioriteiten en Pomodoro-schattingen: $goal';
  }

  @override
  String get newGoal => 'Nieuw doel';

  @override
  String get descriptionOptional => 'Beschrijving (optioneel)';

  @override
  String get create => 'Aanmaken';

  @override
  String get createGoal => 'Doel aanmaken';

  @override
  String get goalsEmptyTitle => 'Stippel je route uit';

  @override
  String get goalsEmptyBody =>
      'Maak een doel en splits het op in taken.\nZie je sterrenbeeld oplichten.';

  @override
  String get treeHint =>
      'Tik om uit/in te klappen  •  Houd vast voor acties  •  Sleep om te verplaatsen';

  @override
  String get errTimeout =>
      'De aanvraag duurde te lang. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get errUnreachable =>
      'Kan de server niet bereiken. Controleer je internetverbinding (of dat Ollama draait).';

  @override
  String get errUnreachablePhone =>
      'Kan de server niet bereiken. Controleer je internetverbinding.';

  @override
  String errNetwork(String error) {
    return 'Netwerkfout: $error';
  }

  @override
  String errKeyRejected(String detail, int status) {
    return 'De API-sleutel is geweigerd ($status): $detail';
  }

  @override
  String errModelNotFound(String detail) {
    return 'Model of eindpunt niet gevonden: $detail\nKies een ander model in de AI-instellingen.';
  }

  @override
  String errRateLimit(String detail) {
    return 'Limiet of quotum bereikt: $detail';
  }

  @override
  String errNoKey(String provider) {
    return 'Nog geen API-sleutel voor $provider. Voeg er een toe in de AI-instellingen.';
  }

  @override
  String get errVoiceNoKey =>
      'Voeg je gratis Groq-API-sleutel toe in de AI-instellingen om spraakinvoer te gebruiken. Haal er een op via console.groq.com/keys';

  @override
  String get errNoSpeech => 'Geen spraak gedetecteerd. Probeer het opnieuw.';

  @override
  String get errVoiceKey =>
      'Ongeldige Groq-API-sleutel. Controleer de AI-instellingen.';

  @override
  String get errTranscription =>
      'Transcriptie mislukt. Controleer je verbinding.';

  @override
  String get timerFocusDone => 'Focussessie voltooid';

  @override
  String get timerBreakDone => 'De pauze is voorbij';

  @override
  String get reportReply => 'Antwoord melden';

  @override
  String get reportBody =>
      'De ontwikkelaar ontvangt dit antwoord, de naam van het model en je opmerking. Verder wordt niets verzonden.';

  @override
  String get reportNote => 'Wat is er mis? (optioneel)';

  @override
  String get reportSent => 'Melding verzonden. Bedankt.';

  @override
  String get reportFailed =>
      'De melding kon niet worden verzonden. Probeer het opnieuw.';
}

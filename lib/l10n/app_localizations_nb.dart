// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => 'Oppgaver';

  @override
  String get calendar => 'Kalender';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => 'Agent';

  @override
  String get noTasks => 'Ingen oppgaver ennå';

  @override
  String get noTasksSubtitle => 'Trykk på + for å lage din første oppgave';

  @override
  String get createTask => 'Opprett oppgave';

  @override
  String get editTask => 'Rediger oppgave';

  @override
  String get deleteTask => 'Slett oppgave';

  @override
  String get deleteTaskConfirm =>
      'Er du sikker på at du vil slette denne oppgaven?';

  @override
  String get title => 'Tittel';

  @override
  String get description => 'Beskrivelse';

  @override
  String get priority => 'Prioritet';

  @override
  String get priorityLow => 'Lav';

  @override
  String get priorityMedium => 'Middels';

  @override
  String get priorityHigh => 'Høy';

  @override
  String get priorityCritical => 'Kritisk';

  @override
  String get statusTodo => 'Å gjøre';

  @override
  String get statusInProgress => 'Pågår';

  @override
  String get statusDone => 'Ferdig';

  @override
  String get dueDate => 'Frist';

  @override
  String get tags => 'Etiketter';

  @override
  String get subtasks => 'Deloppgaver';

  @override
  String get addSubtask => 'Legg til deloppgave';

  @override
  String get estimatedPomodoros => 'Estimerte pomodoroer';

  @override
  String get save => 'Lagre';

  @override
  String get cancel => 'Avbryt';

  @override
  String get delete => 'Slett';

  @override
  String get search => 'Søk i oppgaver...';

  @override
  String get all => 'Alle';

  @override
  String get today => 'I dag';

  @override
  String get tomorrow => 'I morgen';

  @override
  String get overdue => 'Forfalt';

  @override
  String get pomodoroWork => 'Fokustid';

  @override
  String get pomodoroShortBreak => 'Kort pause';

  @override
  String get pomodoroLongBreak => 'Lang pause';

  @override
  String get pomodoroStart => 'Start';

  @override
  String get pomodoroPause => 'Pause';

  @override
  String get pomodoroResume => 'Fortsett';

  @override
  String get pomodoroReset => 'Nullstill';

  @override
  String get pomodoroSkip => 'Hopp over';

  @override
  String get pomodoroSessions => 'Økter';

  @override
  String get pomodoroFocusTime => 'Fokustid';

  @override
  String get pomodoroStreak => 'Rekke';

  @override
  String get pomodoroSettings => 'Tidtakerinnstillinger';

  @override
  String get workDuration => 'Arbeidsvarighet';

  @override
  String get shortBreakDuration => 'Kort pause';

  @override
  String get longBreakDuration => 'Lang pause';

  @override
  String get sessionsBeforeLongBreak => 'Økter før lang pause';

  @override
  String get autoStartBreaks => 'Start pauser automatisk';

  @override
  String get autoStartWork => 'Start arbeid automatisk';

  @override
  String get chatPlaceholder => 'Spør meg om hva som helst...';

  @override
  String get chatSuggestionSchedule => 'Hvordan ser timeplanen min ut?';

  @override
  String get chatSuggestionCreate => 'Opprett en oppgave';

  @override
  String get chatSuggestionFocus => 'Start fokusøkt';

  @override
  String get chatSuggestionSummary => 'Oppsummer dagen';

  @override
  String get clearChat => 'Tøm chat';

  @override
  String get retry => 'Prøv igjen';

  @override
  String get error => 'Noe gikk galt';

  @override
  String get noInternet => 'Ingen internettforbindelse';

  @override
  String get month => 'Måned';

  @override
  String get week => 'Uke';

  @override
  String get day => 'Dag';

  @override
  String get language => 'Språk';

  @override
  String get systemLanguage => 'Systemspråk';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Lyst';

  @override
  String get themeDark => 'Mørkt';

  @override
  String get navFocus => 'Fokus';

  @override
  String get navGoals => 'Mål';

  @override
  String get quickAdd => 'Hurtigtillegg';

  @override
  String get quickAddBar => 'Legg raskt til en oppgave…';

  @override
  String get quickAddHint => 'Ring Jonas fredag kl. 15, haster';

  @override
  String get quickAddReadByAi =>
      'Tolket av KI. Endre teksten for å prøve igjen.';

  @override
  String get quickAddReadOffline =>
      'Tolket uten nett. Endre teksten for å prøve igjen.';

  @override
  String get quickAddRead => 'Tolk';

  @override
  String get addTask => 'Legg til oppgave';

  @override
  String get taskSaveFailed => 'Kunne ikke lagre oppgaven.';

  @override
  String taskAdded(String title) {
    return 'La til «$title»';
  }

  @override
  String get taskSaved => 'Oppgaven er lagret';

  @override
  String get newTask => 'Ny oppgave';

  @override
  String get titleRequired => 'Tittel er påkrevd';

  @override
  String get status => 'Status';

  @override
  String dueOn(String date) {
    return 'Frist: $date';
  }

  @override
  String get setDueDate => 'Angi frist';

  @override
  String get addTag => 'Legg til etikett';

  @override
  String get tagName => 'Etikettnavn';

  @override
  String get add => 'Legg til';

  @override
  String get saveChanges => 'Lagre endringer';

  @override
  String deleteForeverMessage(String title) {
    return '«$title» blir slettet permanent.';
  }

  @override
  String deleteWithSubtasksMessage(String title) {
    return '«$title» og alle deloppgavene blir slettet permanent.';
  }

  @override
  String get emptyTasksTitle => 'Ingenting på listen din';

  @override
  String get emptyTasksBody =>
      'Legg til en oppgave, eller finn delmålene dine under Mål. Trinn vises her når de har frist eller er planlagt i dag.';

  @override
  String get changeStatus => 'Endre status';

  @override
  String get greetingNight => 'Fortsatt våken?';

  @override
  String get greetingMorning => 'God morgen';

  @override
  String get greetingAfternoon => 'God ettermiddag';

  @override
  String get greetingEvening => 'God kveld';

  @override
  String get focusing => 'Fokuserer';

  @override
  String get paused => 'Satt på pause';

  @override
  String get breakLabel => 'Pause';

  @override
  String get startFocus => 'Start fokus';

  @override
  String doneToday(int count) {
    return '$count fullført i dag';
  }

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get niceWork => 'Bra jobbet';

  @override
  String get planMyDay => 'Planlegg dagen';

  @override
  String get planMyDaySubtitle => 'KI fyller kalenderen';

  @override
  String get planMyDayPrompt =>
      'Planlegg dagen min: legg de åpne oppgavene mine inn i kalenderen, de viktigste først, med pauser.';

  @override
  String get planWithAi => 'Planlegg med KI';

  @override
  String planDatePrompt(String date) {
    return 'Planlegg $date: legg de åpne oppgavene mine inn i kalenderen, de viktigste først, med pauser.';
  }

  @override
  String get noTasksScheduled => 'Ingen planlagte oppgaver';

  @override
  String get skipBreak => 'Hopp over pausen';

  @override
  String get newSession => 'Ny økt';

  @override
  String get selectTask => 'Velg en oppgave';

  @override
  String get suggestBreakDown => 'Del opp et mål';

  @override
  String get suggestBreakDownPrompt =>
      'Hjelp meg å dele et mål inn i trinn. Spør meg hva målet er.';

  @override
  String get suggestNow => 'Hva bør jeg gjøre nå?';

  @override
  String get suggestNowPrompt =>
      'Se på oppgavene og kalenderen min, og si meg den ene tingen jeg bør gjøre nå.';

  @override
  String get suggestProgress => 'Hvordan ligger jeg an?';

  @override
  String get suggestProgressPrompt =>
      'Oppsummer fremgangen min og hva som er forfalt.';

  @override
  String get clearChatTitle => 'Tømme denne chatten?';

  @override
  String get clearChatBody => 'Oppgavene og lagrede minner beholdes.';

  @override
  String get clear => 'Tøm';

  @override
  String get aiSettingsAndMemory => 'KI-innstillinger og minne';

  @override
  String get needApiKey =>
      'Legg til en API-nøkkel, eller velg Ollama, for å bruke agenten.';

  @override
  String get needApiKeyPhone => 'Legg til en API-nøkkel for å bruke agenten.';

  @override
  String get settings => 'Innstillinger';

  @override
  String get chatWelcomeTitle => 'Hva skal vi gjøre?';

  @override
  String get chatWelcomeBody =>
      'Jeg kan planlegge dagen, dele opp mål, håndtere oppgaver og starte tidtakeren.';

  @override
  String get chatHint => 'Spør FocusFlow…';

  @override
  String get stop => 'Stopp';

  @override
  String get send => 'Send';

  @override
  String get aiSettings => 'KI-innstillinger';

  @override
  String get provider => 'Leverandør';

  @override
  String get model => 'Modell';

  @override
  String get loadModels => 'Last inn modellene mine';

  @override
  String get customModel => 'Egendefinert modell';

  @override
  String get modelId => 'Modell-ID';

  @override
  String get typeModelId => 'Skriv inn en ID';

  @override
  String get noModels => 'Leverandøren returnerte ingen modeller.';

  @override
  String loadModelsFailed(String error) {
    return 'Kunne ikke laste inn modeller: $error';
  }

  @override
  String get getKey => 'Skaff en nøkkel';

  @override
  String get removeKey => 'Fjern nøkkel';

  @override
  String get apiKey => 'API-nøkkel';

  @override
  String get replaceKey => 'Erstatt lagret nøkkel';

  @override
  String providerApiKey(String provider) {
    return 'API-nøkkel for $provider';
  }

  @override
  String get runsLocally =>
      'Kjører på denne datamaskinen, ingen nøkkel nødvendig';

  @override
  String get keySaved => 'Nøkkel lagret';

  @override
  String get noKeyYet => 'Ingen nøkkel ennå';

  @override
  String get memory => 'Minne';

  @override
  String get memoryEmpty => 'Ingenting husket ennå';

  @override
  String get memoryHint =>
      'Fortell agenten hvordan du jobber, f.eks. «Jeg fokuserer best før lunsj».';

  @override
  String get forget => 'Glem';

  @override
  String get voiceInput => 'Taleinndata';

  @override
  String get voiceEnabled => 'Aktivert med Groq-nøkkelen din';

  @override
  String get voiceNeedsKey => 'Legg til en gratis Groq-nøkkel for å diktere';

  @override
  String get privacyNote =>
      'Nøkler lagres i systemets nøkkelring. Meldingene dine, oppgaver agenten slår opp og fakta den husker, sendes til den valgte leverandøren.';

  @override
  String get stopRecording => 'Stopp opptak';

  @override
  String voiceError(String error) {
    return 'Talefeil: $error';
  }

  @override
  String get micPermission => 'Mikrofontilgang kreves';

  @override
  String get recordingNotFound => 'Fant ikke opptaksfilen';

  @override
  String get recordingTooShort => 'Opptaket er for kort. Snakk lenger.';

  @override
  String transcriptionError(String error) {
    return 'Transkripsjonsfeil: $error';
  }

  @override
  String get actListTasks => 'Så gjennom oppgavene dine';

  @override
  String actAddTask(String title) {
    return 'Legg til oppgave: $title';
  }

  @override
  String actUpdateTask(String title) {
    return 'Oppdater oppgave: $title';
  }

  @override
  String get actUpdateATask => 'Oppdater en oppgave';

  @override
  String actDeleted(String title) {
    return 'Slettet «$title»';
  }

  @override
  String actDeleteConfirm(String title) {
    return 'Slette «$title»?';
  }

  @override
  String get actDeleteATask => 'Slette en oppgave?';

  @override
  String actCheckedDate(String date) {
    return 'Sjekket $date';
  }

  @override
  String get actCheckedCalendar => 'Sjekket kalenderen';

  @override
  String actPlanDate(int count, String date) {
    return 'Plan $date · blokker: $count';
  }

  @override
  String actPlanDay(int count) {
    return 'Dagsplan · blokker: $count';
  }

  @override
  String actBreakDown(String title) {
    return 'Del opp: $title';
  }

  @override
  String get actStartTimer => 'Start fokustimeren';

  @override
  String get actProgress => 'Sjekket fremgangen din';

  @override
  String actRemember(String fact) {
    return 'Husk: $fact';
  }

  @override
  String get actForget => 'Glem et minne';

  @override
  String get untitled => 'Uten tittel';

  @override
  String get taskDeleteFailed =>
      'Oppgaven kunne ikke slettes. Den kan allerede være borte.';

  @override
  String get goal => 'Mål';

  @override
  String get markDone => 'Merk som ferdig';

  @override
  String get reopenTask => 'Åpne oppgaven igjen';

  @override
  String get editInTasks => 'Rediger i Oppgaver';

  @override
  String get deleteGoal => 'Slett mål';

  @override
  String get removeTask => 'Fjern oppgave';

  @override
  String get deleteGoalTitle => 'Slette målet?';

  @override
  String get removeTaskTitle => 'Fjerne oppgaven?';

  @override
  String get remove => 'Fjern';

  @override
  String get taskName => 'Oppgavenavn';

  @override
  String completedOf(int completed, int total) {
    return '$completed av $total fullført';
  }

  @override
  String get task => 'Oppgave';

  @override
  String get breakDownWithAi => 'Del opp med KI';

  @override
  String get goalQuestion => 'Hva vil du oppnå?';

  @override
  String get goalHint => 'Gi ut EP-en min innen mars';

  @override
  String get breakDown => 'Del opp';

  @override
  String breakDownPrompt(String goal) {
    return 'Opprett et mål og del det inn i konkrete trinn med prioriteter og Pomodoro-estimater: $goal';
  }

  @override
  String get newGoal => 'Nytt mål';

  @override
  String get descriptionOptional => 'Beskrivelse (valgfritt)';

  @override
  String get create => 'Opprett';

  @override
  String get createGoal => 'Opprett mål';

  @override
  String get goalsEmptyTitle => 'Stak ut kursen';

  @override
  String get goalsEmptyBody =>
      'Lag et mål og del det inn i oppgaver.\nSe stjernebildet ditt lyse opp.';

  @override
  String get treeHint =>
      'Trykk for å utvide/skjule  •  Hold for handlinger  •  Dra for å flytte';

  @override
  String get errTimeout =>
      'Forespørselen tok for lang tid. Sjekk tilkoblingen og prøv igjen.';

  @override
  String get errUnreachable =>
      'Fikk ikke kontakt med serveren. Sjekk internettforbindelsen (eller at Ollama kjører).';

  @override
  String get errUnreachablePhone =>
      'Fikk ikke kontakt med serveren. Sjekk internettforbindelsen.';

  @override
  String errNetwork(String error) {
    return 'Nettverksfeil: $error';
  }

  @override
  String errKeyRejected(String detail, int status) {
    return 'API-nøkkelen ble avvist ($status): $detail';
  }

  @override
  String errModelNotFound(String detail) {
    return 'Fant ikke modellen eller endepunktet: $detail\nVelg en annen modell i KI-innstillingene.';
  }

  @override
  String errRateLimit(String detail) {
    return 'Grensen eller kvoten er nådd: $detail';
  }

  @override
  String errNoKey(String provider) {
    return 'Ingen API-nøkkel for $provider ennå. Legg til en i KI-innstillingene.';
  }

  @override
  String get errVoiceNoKey =>
      'Legg til den gratis Groq-API-nøkkelen din i KI-innstillingene for å bruke taleinndata. Skaff en på console.groq.com/keys';

  @override
  String get errNoSpeech => 'Ingen tale oppdaget. Prøv igjen.';

  @override
  String get errVoiceKey => 'Ugyldig Groq-API-nøkkel. Sjekk KI-innstillingene.';

  @override
  String get errTranscription =>
      'Transkripsjonen mislyktes. Sjekk tilkoblingen.';

  @override
  String get timerFocusDone => 'Fokusøkten er fullført';

  @override
  String get timerBreakDone => 'Pausen er over';

  @override
  String get reportReply => 'Rapporter svaret';

  @override
  String get reportBody =>
      'Utvikleren mottar dette svaret, navnet på modellen og merknaden din. Ingenting annet sendes.';

  @override
  String get reportNote => 'Hva er galt? (valgfritt)';

  @override
  String get reportSent => 'Rapporten er sendt. Takk.';

  @override
  String get reportFailed => 'Kunne ikke sende rapporten. Prøv igjen.';
}

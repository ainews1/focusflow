// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Latvian (`lv`).
class AppLocalizationsLv extends AppLocalizations {
  AppLocalizationsLv([String locale = 'lv']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => 'Uzdevumi';

  @override
  String get calendar => 'Kalendārs';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => 'Asistents';

  @override
  String get noTasks => 'Uzdevumu vēl nav';

  @override
  String get noTasksSubtitle => 'Pieskarieties +, lai izveidotu pirmo uzdevumu';

  @override
  String get createTask => 'Izveidot uzdevumu';

  @override
  String get editTask => 'Rediģēt uzdevumu';

  @override
  String get deleteTask => 'Dzēst uzdevumu';

  @override
  String get deleteTaskConfirm => 'Vai tiešām vēlaties dzēst šo uzdevumu?';

  @override
  String get title => 'Nosaukums';

  @override
  String get description => 'Apraksts';

  @override
  String get priority => 'Prioritāte';

  @override
  String get priorityLow => 'Zema';

  @override
  String get priorityMedium => 'Vidēja';

  @override
  String get priorityHigh => 'Augsta';

  @override
  String get priorityCritical => 'Kritiska';

  @override
  String get statusTodo => 'Jāizdara';

  @override
  String get statusInProgress => 'Procesā';

  @override
  String get statusDone => 'Pabeigts';

  @override
  String get dueDate => 'Termiņš';

  @override
  String get tags => 'Birkas';

  @override
  String get subtasks => 'Apakšuzdevumi';

  @override
  String get addSubtask => 'Pievienot apakšuzdevumu';

  @override
  String get estimatedPomodoros => 'Paredzamie Pomodoro';

  @override
  String get save => 'Saglabāt';

  @override
  String get cancel => 'Atcelt';

  @override
  String get delete => 'Dzēst';

  @override
  String get search => 'Meklēt uzdevumus...';

  @override
  String get all => 'Visi';

  @override
  String get today => 'Šodien';

  @override
  String get tomorrow => 'Rīt';

  @override
  String get overdue => 'Kavējas';

  @override
  String get pomodoroWork => 'Fokusa laiks';

  @override
  String get pomodoroShortBreak => 'Īss pārtraukums';

  @override
  String get pomodoroLongBreak => 'Garš pārtraukums';

  @override
  String get pomodoroStart => 'Sākt';

  @override
  String get pomodoroPause => 'Pauze';

  @override
  String get pomodoroResume => 'Turpināt';

  @override
  String get pomodoroReset => 'Atiestatīt';

  @override
  String get pomodoroSkip => 'Izlaist';

  @override
  String get pomodoroSessions => 'Sesijas';

  @override
  String get pomodoroFocusTime => 'Fokusa laiks';

  @override
  String get pomodoroStreak => 'Sērija';

  @override
  String get pomodoroSettings => 'Taimera iestatījumi';

  @override
  String get workDuration => 'Darba ilgums';

  @override
  String get shortBreakDuration => 'Īss pārtraukums';

  @override
  String get longBreakDuration => 'Garš pārtraukums';

  @override
  String get sessionsBeforeLongBreak => 'Sesijas līdz garajam pārtraukumam';

  @override
  String get autoStartBreaks => 'Automātiski sākt pārtraukumus';

  @override
  String get autoStartWork => 'Automātiski sākt darbu';

  @override
  String get chatPlaceholder => 'Jautājiet man jebko...';

  @override
  String get chatSuggestionSchedule => 'Kāds ir mans grafiks?';

  @override
  String get chatSuggestionCreate => 'Izveidot uzdevumu';

  @override
  String get chatSuggestionFocus => 'Sākt fokusa sesiju';

  @override
  String get chatSuggestionSummary => 'Dienas kopsavilkums';

  @override
  String get clearChat => 'Notīrīt sarunu';

  @override
  String get retry => 'Mēģināt vēlreiz';

  @override
  String get error => 'Kaut kas nogāja greizi';

  @override
  String get noInternet => 'Nav interneta savienojuma';

  @override
  String get month => 'Mēnesis';

  @override
  String get week => 'Nedēļa';

  @override
  String get day => 'Diena';

  @override
  String get language => 'Valoda';

  @override
  String get systemLanguage => 'Sistēmas valoda';

  @override
  String get theme => 'Motīvs';

  @override
  String get themeLight => 'Gaišs';

  @override
  String get themeDark => 'Tumšs';

  @override
  String get navFocus => 'Fokuss';

  @override
  String get navGoals => 'Mērķi';

  @override
  String get quickAdd => 'Ātri pievienot';

  @override
  String get quickAddBar => 'Ātri pievienot uzdevumu…';

  @override
  String get quickAddHint => 'Piezvanīt Jonasam piektdien 15:00, steidzami';

  @override
  String get quickAddReadByAi =>
      'Nolasīja MI. Labojiet tekstu, lai mēģinātu vēlreiz.';

  @override
  String get quickAddReadOffline =>
      'Nolasīts bezsaistē. Labojiet tekstu, lai mēģinātu vēlreiz.';

  @override
  String get quickAddRead => 'Nolasīt';

  @override
  String get addTask => 'Pievienot uzdevumu';

  @override
  String get taskSaveFailed => 'Neizdevās saglabāt uzdevumu.';

  @override
  String taskAdded(String title) {
    return 'Pievienots: “$title”';
  }

  @override
  String get taskSaved => 'Uzdevums saglabāts';

  @override
  String get newTask => 'Jauns uzdevums';

  @override
  String get titleRequired => 'Nosaukums ir obligāts';

  @override
  String get status => 'Statuss';

  @override
  String dueOn(String date) {
    return 'Termiņš: $date';
  }

  @override
  String get setDueDate => 'Iestatīt termiņu';

  @override
  String get addTag => 'Pievienot birku';

  @override
  String get tagName => 'Birkas nosaukums';

  @override
  String get add => 'Pievienot';

  @override
  String get saveChanges => 'Saglabāt izmaiņas';

  @override
  String deleteForeverMessage(String title) {
    return '“$title” tiks neatgriezeniski dzēsts.';
  }

  @override
  String deleteWithSubtasksMessage(String title) {
    return '“$title” un visi tā apakšuzdevumi tiks neatgriezeniski dzēsti.';
  }

  @override
  String get emptyTasksTitle => 'Jūsu saraksts ir tukšs';

  @override
  String get emptyTasksBody =>
      'Pievienojiet uzdevumu vai atrodiet mērķu soļus sadaļā “Mērķi”. Soļi šeit parādās, kad to termiņš ir šodien vai tie ir ieplānoti šodienai.';

  @override
  String get changeStatus => 'Mainīt statusu';

  @override
  String get greetingNight => 'Vēl nomodā?';

  @override
  String get greetingMorning => 'Labrīt';

  @override
  String get greetingAfternoon => 'Labdien';

  @override
  String get greetingEvening => 'Labvakar';

  @override
  String get focusing => 'Koncentrējas';

  @override
  String get paused => 'Pauzēts';

  @override
  String get breakLabel => 'Pārtraukums';

  @override
  String get startFocus => 'Sākt fokusu';

  @override
  String doneToday(int count) {
    return 'Šodien paveikts: $count';
  }

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get niceWork => 'Labs darbs';

  @override
  String get planMyDay => 'Ieplānot dienu';

  @override
  String get planMyDaySubtitle => 'MI aizpildīs kalendāru';

  @override
  String get planMyDayPrompt =>
      'Ieplāno manu dienu: ievieto nepabeigtos uzdevumus kalendārā, svarīgākos vispirms, ar pārtraukumiem.';

  @override
  String get planWithAi => 'Plānot ar MI';

  @override
  String planDatePrompt(String date) {
    return 'Ieplāno $date: ievieto nepabeigtos uzdevumus kalendārā, svarīgākos vispirms, ar pārtraukumiem.';
  }

  @override
  String get noTasksScheduled => 'Nav ieplānotu uzdevumu';

  @override
  String get skipBreak => 'Izlaist pārtraukumu';

  @override
  String get newSession => 'Jauna sesija';

  @override
  String get selectTask => 'Izvēlieties uzdevumu';

  @override
  String get suggestBreakDown => 'Sadalīt mērķi soļos';

  @override
  String get suggestBreakDownPrompt =>
      'Palīdzi man sadalīt mērķi soļos. Pajautā, kāds ir mans mērķis.';

  @override
  String get suggestNow => 'Ko man tagad darīt?';

  @override
  String get suggestNowPrompt =>
      'Apskati manus uzdevumus un kalendāru un pasaki vienu lietu, kas jādara tagad.';

  @override
  String get suggestProgress => 'Kā man veicas?';

  @override
  String get suggestProgressPrompt =>
      'Apkopo manu progresu un to, kas kavējas.';

  @override
  String get clearChatTitle => 'Notīrīt šo sarunu?';

  @override
  String get clearChatBody => 'Uzdevumi un saglabātās atmiņas paliks.';

  @override
  String get clear => 'Notīrīt';

  @override
  String get aiSettingsAndMemory => 'MI iestatījumi un atmiņa';

  @override
  String get needApiKey =>
      'Lai lietotu asistentu, pievienojiet API atslēgu vai izvēlieties Ollama.';

  @override
  String get needApiKeyPhone =>
      'Lai lietotu asistentu, pievienojiet API atslēgu.';

  @override
  String get settings => 'Iestatījumi';

  @override
  String get chatWelcomeTitle => 'Ko darīsim?';

  @override
  String get chatWelcomeBody =>
      'Es varu ieplānot dienu, sadalīt mērķus, pārvaldīt uzdevumus un palaist taimeri.';

  @override
  String get chatHint => 'Jautājiet FocusFlow…';

  @override
  String get stop => 'Apturēt';

  @override
  String get send => 'Sūtīt';

  @override
  String get aiSettings => 'MI iestatījumi';

  @override
  String get provider => 'Pakalpojuma sniedzējs';

  @override
  String get model => 'Modelis';

  @override
  String get loadModels => 'Ielādēt manus modeļus';

  @override
  String get customModel => 'Pielāgots modelis';

  @override
  String get modelId => 'Modeļa ID';

  @override
  String get typeModelId => 'Ievadīt ID';

  @override
  String get noModels => 'Pakalpojuma sniedzējs neatgrieza nevienu modeli.';

  @override
  String loadModelsFailed(String error) {
    return 'Neizdevās ielādēt modeļus: $error';
  }

  @override
  String get getKey => 'Iegūt atslēgu';

  @override
  String get removeKey => 'Noņemt atslēgu';

  @override
  String get apiKey => 'API atslēga';

  @override
  String get replaceKey => 'Aizstāt saglabāto atslēgu';

  @override
  String providerApiKey(String provider) {
    return '$provider API atslēga';
  }

  @override
  String get runsLocally => 'Darbojas šajā datorā, atslēga nav vajadzīga';

  @override
  String get keySaved => 'Atslēga saglabāta';

  @override
  String get noKeyYet => 'Atslēgas vēl nav';

  @override
  String get memory => 'Atmiņa';

  @override
  String get memoryEmpty => 'Vēl nekas nav iegaumēts';

  @override
  String get memoryHint =>
      'Pastāstiet asistentam, kā strādājat, piem., “Vislabāk koncentrējos līdz pusdienlaikam”.';

  @override
  String get forget => 'Aizmirst';

  @override
  String get voiceInput => 'Balss ievade';

  @override
  String get voiceEnabled => 'Ieslēgta ar jūsu Groq atslēgu';

  @override
  String get voiceNeedsKey =>
      'Pievienojiet bezmaksas Groq atslēgu, lai diktētu';

  @override
  String get privacyNote =>
      'Atslēgas glabājas sistēmas atslēgu krātuvē. Jūsu ziņas, asistenta skatītie uzdevumi un iegaumētie fakti tiek nosūtīti izvēlētajam pakalpojuma sniedzējam.';

  @override
  String get stopRecording => 'Apturēt ierakstu';

  @override
  String voiceError(String error) {
    return 'Balss ievades kļūda: $error';
  }

  @override
  String get micPermission => 'Nepieciešama mikrofona atļauja';

  @override
  String get recordingNotFound => 'Ieraksta fails nav atrasts';

  @override
  String get recordingTooShort => 'Ieraksts ir pārāk īss. Runājiet ilgāk.';

  @override
  String transcriptionError(String error) {
    return 'Transkripcijas kļūda: $error';
  }

  @override
  String get actListTasks => 'Apskatīja jūsu uzdevumus';

  @override
  String actAddTask(String title) {
    return 'Pievienot uzdevumu: $title';
  }

  @override
  String actUpdateTask(String title) {
    return 'Atjaunināt uzdevumu: $title';
  }

  @override
  String get actUpdateATask => 'Atjaunināt uzdevumu';

  @override
  String actDeleted(String title) {
    return 'Dzēsts: “$title”';
  }

  @override
  String actDeleteConfirm(String title) {
    return 'Dzēst “$title”?';
  }

  @override
  String get actDeleteATask => 'Dzēst uzdevumu?';

  @override
  String actCheckedDate(String date) {
    return 'Pārbaudīts: $date';
  }

  @override
  String get actCheckedCalendar => 'Kalendārs pārbaudīts';

  @override
  String actPlanDate(int count, String date) {
    return 'Plāns $date · bloki: $count';
  }

  @override
  String actPlanDay(int count) {
    return 'Dienas plāns · bloki: $count';
  }

  @override
  String actBreakDown(String title) {
    return 'Sadalīt: $title';
  }

  @override
  String get actStartTimer => 'Palaist fokusa taimeri';

  @override
  String get actProgress => 'Pārbaudīts jūsu progress';

  @override
  String actRemember(String fact) {
    return 'Iegaumēt: $fact';
  }

  @override
  String get actForget => 'Aizmirst atmiņu';

  @override
  String get untitled => 'Bez nosaukuma';

  @override
  String get taskDeleteFailed =>
      'Uzdevumu neizdevās dzēst. Iespējams, tā vairs nav.';

  @override
  String get goal => 'Mērķis';

  @override
  String get markDone => 'Atzīmēt kā pabeigtu';

  @override
  String get reopenTask => 'Atvērt uzdevumu no jauna';

  @override
  String get editInTasks => 'Rediģēt uzdevumos';

  @override
  String get deleteGoal => 'Dzēst mērķi';

  @override
  String get removeTask => 'Noņemt uzdevumu';

  @override
  String get deleteGoalTitle => 'Dzēst mērķi?';

  @override
  String get removeTaskTitle => 'Noņemt uzdevumu?';

  @override
  String get remove => 'Noņemt';

  @override
  String get taskName => 'Uzdevuma nosaukums';

  @override
  String completedOf(int completed, int total) {
    return 'Pabeigti $completed no $total';
  }

  @override
  String get task => 'Uzdevums';

  @override
  String get breakDownWithAi => 'Sadalīt ar MI';

  @override
  String get goalQuestion => 'Ko vēlaties sasniegt?';

  @override
  String get goalHint => 'Izdot savu EP līdz martam';

  @override
  String get breakDown => 'Sadalīt';

  @override
  String breakDownPrompt(String goal) {
    return 'Izveido mērķi un sadali to konkrētos soļos ar prioritātēm un Pomodoro aplēsēm: $goal';
  }

  @override
  String get newGoal => 'Jauns mērķis';

  @override
  String get descriptionOptional => 'Apraksts (neobligāts)';

  @override
  String get create => 'Izveidot';

  @override
  String get createGoal => 'Izveidot mērķi';

  @override
  String get goalsEmptyTitle => 'Iezīmējiet savu ceļu';

  @override
  String get goalsEmptyBody =>
      'Izveidojiet mērķi un sadaliet to uzdevumos.\nVērojiet, kā iemirdzas jūsu zvaigznājs.';

  @override
  String get treeHint =>
      'Pieskarieties, lai izvērstu/sakļautu  •  Turiet darbībām  •  Velciet, lai pārvietotu';

  @override
  String get errTimeout =>
      'Pieprasījumam beidzās laiks. Pārbaudiet savienojumu un mēģiniet vēlreiz.';

  @override
  String get errUnreachable =>
      'Neizdevās sasniegt serveri. Pārbaudiet interneta savienojumu (vai to, ka darbojas Ollama).';

  @override
  String get errUnreachablePhone =>
      'Neizdevās sasniegt serveri. Pārbaudiet interneta savienojumu.';

  @override
  String errNetwork(String error) {
    return 'Tīkla kļūda: $error';
  }

  @override
  String errKeyRejected(String detail, int status) {
    return 'API atslēga tika noraidīta ($status): $detail';
  }

  @override
  String errModelNotFound(String detail) {
    return 'Modelis vai adrese nav atrasta: $detail\nIzvēlieties citu modeli MI iestatījumos.';
  }

  @override
  String errRateLimit(String detail) {
    return 'Sasniegts pieprasījumu limits vai kvota: $detail';
  }

  @override
  String errNoKey(String provider) {
    return 'Vēl nav $provider API atslēgas. Pievienojiet to MI iestatījumos.';
  }

  @override
  String get errVoiceNoKey =>
      'Lai izmantotu balss ievadi, MI iestatījumos pievienojiet bezmaksas Groq API atslēgu. Iegūstiet to console.groq.com/keys';

  @override
  String get errNoSpeech => 'Runa netika uztverta. Mēģiniet vēlreiz.';

  @override
  String get errVoiceKey =>
      'Nederīga Groq API atslēga. Pārbaudiet MI iestatījumus.';

  @override
  String get errTranscription =>
      'Transkripcija neizdevās. Pārbaudiet savienojumu.';

  @override
  String get timerFocusDone => 'Fokusa sesija pabeigta';

  @override
  String get timerBreakDone => 'Pauze ir beigusies';

  @override
  String get reportReply => 'Ziņot par atbildi';

  @override
  String get reportBody =>
      'Izstrādātājs saņem šo atbildi, modeļa nosaukumu un tavu piezīmi. Nekas cits netiek nosūtīts.';

  @override
  String get reportNote => 'Kas nav kārtībā? (neobligāti)';

  @override
  String get reportSent => 'Ziņojums nosūtīts. Paldies.';

  @override
  String get reportFailed => 'Neizdevās nosūtīt ziņojumu. Mēģini vēlreiz.';
}

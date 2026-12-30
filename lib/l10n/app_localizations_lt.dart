// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Lithuanian (`lt`).
class AppLocalizationsLt extends AppLocalizations {
  AppLocalizationsLt([String locale = 'lt']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => 'Užduotys';

  @override
  String get calendar => 'Kalendorius';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => 'Asistentas';

  @override
  String get noTasks => 'Užduočių kol kas nėra';

  @override
  String get noTasksSubtitle => 'Paspauskite +, kad sukurtumėte pirmą užduotį';

  @override
  String get createTask => 'Sukurti užduotį';

  @override
  String get editTask => 'Redaguoti užduotį';

  @override
  String get deleteTask => 'Ištrinti užduotį';

  @override
  String get deleteTaskConfirm => 'Ar tikrai norite ištrinti šią užduotį?';

  @override
  String get title => 'Pavadinimas';

  @override
  String get description => 'Aprašymas';

  @override
  String get priority => 'Prioritetas';

  @override
  String get priorityLow => 'Žemas';

  @override
  String get priorityMedium => 'Vidutinis';

  @override
  String get priorityHigh => 'Aukštas';

  @override
  String get priorityCritical => 'Kritinis';

  @override
  String get statusTodo => 'Reikia padaryti';

  @override
  String get statusInProgress => 'Vykdoma';

  @override
  String get statusDone => 'Atlikta';

  @override
  String get dueDate => 'Terminas';

  @override
  String get tags => 'Žymos';

  @override
  String get subtasks => 'Antrinės užduotys';

  @override
  String get addSubtask => 'Pridėti antrinę užduotį';

  @override
  String get estimatedPomodoros => 'Numatomas Pomodoro skaičius';

  @override
  String get save => 'Išsaugoti';

  @override
  String get cancel => 'Atšaukti';

  @override
  String get delete => 'Ištrinti';

  @override
  String get search => 'Ieškoti užduočių...';

  @override
  String get all => 'Visos';

  @override
  String get today => 'Šiandien';

  @override
  String get tomorrow => 'Rytoj';

  @override
  String get overdue => 'Vėluojančios';

  @override
  String get pomodoroWork => 'Susikaupimo laikas';

  @override
  String get pomodoroShortBreak => 'Trumpa pertrauka';

  @override
  String get pomodoroLongBreak => 'Ilga pertrauka';

  @override
  String get pomodoroStart => 'Pradėti';

  @override
  String get pomodoroPause => 'Pristabdyti';

  @override
  String get pomodoroResume => 'Tęsti';

  @override
  String get pomodoroReset => 'Iš naujo';

  @override
  String get pomodoroSkip => 'Praleisti';

  @override
  String get pomodoroSessions => 'Sesijos';

  @override
  String get pomodoroFocusTime => 'Susikaupimo laikas';

  @override
  String get pomodoroStreak => 'Serija';

  @override
  String get pomodoroSettings => 'Laikmačio nustatymai';

  @override
  String get workDuration => 'Darbo trukmė';

  @override
  String get shortBreakDuration => 'Trumpa pertrauka';

  @override
  String get longBreakDuration => 'Ilga pertrauka';

  @override
  String get sessionsBeforeLongBreak => 'Sesijų iki ilgos pertraukos';

  @override
  String get autoStartBreaks => 'Automatiškai pradėti pertraukas';

  @override
  String get autoStartWork => 'Automatiškai pradėti darbą';

  @override
  String get chatPlaceholder => 'Klauskite bet ko...';

  @override
  String get chatSuggestionSchedule => 'Koks mano tvarkaraštis?';

  @override
  String get chatSuggestionCreate => 'Sukurti užduotį';

  @override
  String get chatSuggestionFocus => 'Pradėti susikaupimo sesiją';

  @override
  String get chatSuggestionSummary => 'Dienos santrauka';

  @override
  String get clearChat => 'Išvalyti pokalbį';

  @override
  String get retry => 'Bandyti dar kartą';

  @override
  String get error => 'Kažkas nutiko';

  @override
  String get noInternet => 'Nėra interneto ryšio';

  @override
  String get month => 'Mėnuo';

  @override
  String get week => 'Savaitė';

  @override
  String get day => 'Diena';

  @override
  String get language => 'Kalba';

  @override
  String get systemLanguage => 'Sistemos kalba';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Šviesi';

  @override
  String get themeDark => 'Tamsi';

  @override
  String get navFocus => 'Fokusas';

  @override
  String get navGoals => 'Tikslai';

  @override
  String get quickAdd => 'Greitai pridėti';

  @override
  String get quickAddBar => 'Greitai pridėti užduotį…';

  @override
  String get quickAddHint => 'Paskambinti Jonui penktadienį 15:00, skubu';

  @override
  String get quickAddReadByAi =>
      'Perskaitė DI. Pakeiskite tekstą, kad bandytumėte dar kartą.';

  @override
  String get quickAddReadOffline =>
      'Perskaityta neprisijungus. Pakeiskite tekstą, kad bandytumėte dar kartą.';

  @override
  String get quickAddRead => 'Perskaityti';

  @override
  String get addTask => 'Pridėti užduotį';

  @override
  String get taskSaveFailed => 'Nepavyko išsaugoti užduoties.';

  @override
  String taskAdded(String title) {
    return 'Pridėta „$title“';
  }

  @override
  String get taskSaved => 'Užduotis išsaugota';

  @override
  String get newTask => 'Nauja užduotis';

  @override
  String get titleRequired => 'Įveskite pavadinimą';

  @override
  String get status => 'Būsena';

  @override
  String dueOn(String date) {
    return 'Terminas: $date';
  }

  @override
  String get setDueDate => 'Nustatyti terminą';

  @override
  String get addTag => 'Pridėti žymą';

  @override
  String get tagName => 'Žymos pavadinimas';

  @override
  String get add => 'Pridėti';

  @override
  String get saveChanges => 'Išsaugoti pakeitimus';

  @override
  String deleteForeverMessage(String title) {
    return '„$title“ bus ištrinta visam laikui.';
  }

  @override
  String deleteWithSubtasksMessage(String title) {
    return '„$title“ ir visos antrinės užduotys bus ištrintos visam laikui.';
  }

  @override
  String get emptyTasksTitle => 'Jūsų sąrašas tuščias';

  @override
  String get emptyTasksBody =>
      'Pridėkite užduotį arba raskite tikslų žingsnius skiltyje „Tikslai“. Žingsniai čia atsiranda, kai jų terminas yra šiandien arba jie suplanuoti šiandienai.';

  @override
  String get changeStatus => 'Keisti būseną';

  @override
  String get greetingNight => 'Dar nemiegate?';

  @override
  String get greetingMorning => 'Labas rytas';

  @override
  String get greetingAfternoon => 'Laba diena';

  @override
  String get greetingEvening => 'Labas vakaras';

  @override
  String get focusing => 'Susikaupta';

  @override
  String get paused => 'Pristabdyta';

  @override
  String get breakLabel => 'Pertrauka';

  @override
  String get startFocus => 'Pradėti fokusą';

  @override
  String doneToday(int count) {
    return 'Šiandien atlikta: $count';
  }

  @override
  String minutesShort(int count) {
    return '$count min.';
  }

  @override
  String get niceWork => 'Puikus darbas';

  @override
  String get planMyDay => 'Suplanuoti dieną';

  @override
  String get planMyDaySubtitle => 'DI užpildys kalendorių';

  @override
  String get planMyDayPrompt =>
      'Suplanuok mano dieną: įrašyk neatliktas užduotis į kalendorių, svarbiausias pirmiausia, su pertraukomis.';

  @override
  String get planWithAi => 'Planuoti su DI';

  @override
  String planDatePrompt(String date) {
    return 'Suplanuok $date: įrašyk neatliktas užduotis į kalendorių, svarbiausias pirmiausia, su pertraukomis.';
  }

  @override
  String get noTasksScheduled => 'Suplanuotų užduočių nėra';

  @override
  String get skipBreak => 'Praleisti pertrauką';

  @override
  String get newSession => 'Nauja sesija';

  @override
  String get selectTask => 'Pasirinkite užduotį';

  @override
  String get suggestBreakDown => 'Išskaidyti tikslą';

  @override
  String get suggestBreakDownPrompt =>
      'Padėk man išskaidyti tikslą į žingsnius. Paklausk, koks mano tikslas.';

  @override
  String get suggestNow => 'Ką man dabar daryti?';

  @override
  String get suggestNowPrompt =>
      'Peržiūrėk mano užduotis bei kalendorių ir pasakyk vieną dalyką, kurį turėčiau daryti dabar.';

  @override
  String get suggestProgress => 'Kaip man sekasi?';

  @override
  String get suggestProgressPrompt =>
      'Apibendrink mano pažangą ir pasakyk, kas vėluoja.';

  @override
  String get clearChatTitle => 'Išvalyti šį pokalbį?';

  @override
  String get clearChatBody => 'Užduotys ir išsaugoti prisiminimai išliks.';

  @override
  String get clear => 'Išvalyti';

  @override
  String get aiSettingsAndMemory => 'DI nustatymai ir atmintis';

  @override
  String get needApiKey =>
      'Kad galėtumėte naudoti asistentą, pridėkite API raktą arba pasirinkite „Ollama“.';

  @override
  String get needApiKeyPhone =>
      'Kad galėtumėte naudoti asistentą, pridėkite API raktą.';

  @override
  String get settings => 'Nustatymai';

  @override
  String get chatWelcomeTitle => 'Ką veiksime?';

  @override
  String get chatWelcomeBody =>
      'Galiu suplanuoti dieną, išskaidyti tikslus, tvarkyti užduotis ir paleisti laikmatį.';

  @override
  String get chatHint => 'Klauskite „FocusFlow“…';

  @override
  String get stop => 'Stabdyti';

  @override
  String get send => 'Siųsti';

  @override
  String get aiSettings => 'DI nustatymai';

  @override
  String get provider => 'Teikėjas';

  @override
  String get model => 'Modelis';

  @override
  String get loadModels => 'Įkelti mano modelius';

  @override
  String get customModel => 'Kitas modelis';

  @override
  String get modelId => 'Modelio ID';

  @override
  String get typeModelId => 'Įvesti ID';

  @override
  String get noModels => 'Teikėjas negrąžino jokių modelių.';

  @override
  String loadModelsFailed(String error) {
    return 'Nepavyko įkelti modelių: $error';
  }

  @override
  String get getKey => 'Gauti raktą';

  @override
  String get removeKey => 'Pašalinti raktą';

  @override
  String get apiKey => 'API raktas';

  @override
  String get replaceKey => 'Pakeisti išsaugotą raktą';

  @override
  String providerApiKey(String provider) {
    return '$provider API raktas';
  }

  @override
  String get runsLocally => 'Veikia šiame kompiuteryje, rakto nereikia';

  @override
  String get keySaved => 'Raktas išsaugotas';

  @override
  String get noKeyYet => 'Rakto dar nėra';

  @override
  String get memory => 'Atmintis';

  @override
  String get memoryEmpty => 'Kol kas nieko neįsiminta';

  @override
  String get memoryHint =>
      'Papasakokite asistentui, kaip dirbate, pvz., „Geriausiai susikaupiu iki pietų“.';

  @override
  String get forget => 'Pamiršti';

  @override
  String get voiceInput => 'Įvestis balsu';

  @override
  String get voiceEnabled => 'Įjungta su jūsų „Groq“ raktu';

  @override
  String get voiceNeedsKey =>
      'Pridėkite nemokamą „Groq“ raktą, kad galėtumėte diktuoti';

  @override
  String get privacyNote =>
      'Raktai saugomi sistemos raktų saugykloje. Jūsų žinutės, asistento peržiūrimos užduotys ir įsiminti faktai siunčiami pasirinktam teikėjui.';

  @override
  String get stopRecording => 'Stabdyti įrašymą';

  @override
  String voiceError(String error) {
    return 'Balso įvesties klaida: $error';
  }

  @override
  String get micPermission => 'Reikalingas mikrofono leidimas';

  @override
  String get recordingNotFound => 'Įrašo failas nerastas';

  @override
  String get recordingTooShort => 'Įrašas per trumpas. Kalbėkite ilgiau.';

  @override
  String transcriptionError(String error) {
    return 'Transkribavimo klaida: $error';
  }

  @override
  String get actListTasks => 'Peržiūrėjo jūsų užduotis';

  @override
  String actAddTask(String title) {
    return 'Pridėti užduotį: $title';
  }

  @override
  String actUpdateTask(String title) {
    return 'Atnaujinti užduotį: $title';
  }

  @override
  String get actUpdateATask => 'Atnaujinti užduotį';

  @override
  String actDeleted(String title) {
    return 'Ištrinta „$title“';
  }

  @override
  String actDeleteConfirm(String title) {
    return 'Ištrinti „$title“?';
  }

  @override
  String get actDeleteATask => 'Ištrinti užduotį?';

  @override
  String actCheckedDate(String date) {
    return 'Patikrinta: $date';
  }

  @override
  String get actCheckedCalendar => 'Patikrintas kalendorius';

  @override
  String actPlanDate(int count, String date) {
    return 'Planas $date · blokai: $count';
  }

  @override
  String actPlanDay(int count) {
    return 'Dienos planas · blokai: $count';
  }

  @override
  String actBreakDown(String title) {
    return 'Išskaidyti: $title';
  }

  @override
  String get actStartTimer => 'Paleisti fokuso laikmatį';

  @override
  String get actProgress => 'Patikrinta jūsų pažanga';

  @override
  String actRemember(String fact) {
    return 'Įsiminti: $fact';
  }

  @override
  String get actForget => 'Pamiršti prisiminimą';

  @override
  String get untitled => 'Be pavadinimo';

  @override
  String get taskDeleteFailed =>
      'Nepavyko ištrinti užduoties. Galbūt jos jau nebėra.';

  @override
  String get goal => 'Tikslas';

  @override
  String get markDone => 'Pažymėti kaip atliktą';

  @override
  String get reopenTask => 'Atverti užduotį iš naujo';

  @override
  String get editInTasks => 'Redaguoti užduotyse';

  @override
  String get deleteGoal => 'Ištrinti tikslą';

  @override
  String get removeTask => 'Pašalinti užduotį';

  @override
  String get deleteGoalTitle => 'Ištrinti tikslą?';

  @override
  String get removeTaskTitle => 'Pašalinti užduotį?';

  @override
  String get remove => 'Pašalinti';

  @override
  String get taskName => 'Užduoties pavadinimas';

  @override
  String completedOf(int completed, int total) {
    return 'Atlikta $completed iš $total';
  }

  @override
  String get task => 'Užduotis';

  @override
  String get breakDownWithAi => 'Išskaidyti su DI';

  @override
  String get goalQuestion => 'Ką norite pasiekti?';

  @override
  String get goalHint => 'Išleisti savo EP iki kovo';

  @override
  String get breakDown => 'Išskaidyti';

  @override
  String breakDownPrompt(String goal) {
    return 'Sukurk tikslą ir išskaidyk jį į konkrečius žingsnius su prioritetais ir Pomodoro įverčiais: $goal';
  }

  @override
  String get newGoal => 'Naujas tikslas';

  @override
  String get descriptionOptional => 'Aprašymas (nebūtina)';

  @override
  String get create => 'Sukurti';

  @override
  String get createGoal => 'Sukurti tikslą';

  @override
  String get goalsEmptyTitle => 'Nubrėžkite savo kelią';

  @override
  String get goalsEmptyBody =>
      'Sukurkite tikslą, išskaidykite jį į užduotis.\nStebėkite, kaip įsižiebia jūsų žvaigždynas.';

  @override
  String get treeHint =>
      'Bakstelėkite, kad išskleistumėte  •  Palaikykite veiksmams  •  Vilkite, kad perkeltumėte';

  @override
  String get errTimeout =>
      'Baigėsi užklausos laikas. Patikrinkite ryšį ir bandykite dar kartą.';

  @override
  String get errUnreachable =>
      'Nepavyko pasiekti serverio. Patikrinkite interneto ryšį (arba ar veikia „Ollama“).';

  @override
  String get errUnreachablePhone =>
      'Nepavyko pasiekti serverio. Patikrinkite interneto ryšį.';

  @override
  String errNetwork(String error) {
    return 'Tinklo klaida: $error';
  }

  @override
  String errKeyRejected(String detail, int status) {
    return 'API raktas atmestas ($status): $detail';
  }

  @override
  String errModelNotFound(String detail) {
    return 'Modelis arba adresas nerastas: $detail\nPasirinkite kitą modelį DI nustatymuose.';
  }

  @override
  String errRateLimit(String detail) {
    return 'Pasiektas užklausų limitas arba kvota: $detail';
  }

  @override
  String errNoKey(String provider) {
    return 'Dar nėra $provider API rakto. Pridėkite jį DI nustatymuose.';
  }

  @override
  String get errVoiceNoKey =>
      'Kad galėtumėte naudoti įvestį balsu, DI nustatymuose pridėkite nemokamą „Groq“ API raktą. Jį gausite console.groq.com/keys';

  @override
  String get errNoSpeech => 'Kalbos neaptikta. Bandykite dar kartą.';

  @override
  String get errVoiceKey =>
      'Netinkamas „Groq“ API raktas. Patikrinkite DI nustatymus.';

  @override
  String get errTranscription => 'Transkribuoti nepavyko. Patikrinkite ryšį.';

  @override
  String get timerFocusDone => 'Fokuso sesija baigta';

  @override
  String get timerBreakDone => 'Pertrauka baigėsi';

  @override
  String get reportReply => 'Pranešti apie atsakymą';

  @override
  String get reportBody =>
      'Kūrėjas gauna šį atsakymą, modelio pavadinimą ir tavo pastabą. Daugiau niekas nesiunčiama.';

  @override
  String get reportNote => 'Kas negerai? (neprivaloma)';

  @override
  String get reportSent => 'Pranešimas išsiųstas. Ačiū.';

  @override
  String get reportFailed => 'Nepavyko išsiųsti pranešimo. Bandyk dar kartą.';
}

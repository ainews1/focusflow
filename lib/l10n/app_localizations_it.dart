// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => 'Attività';

  @override
  String get calendar => 'Calendario';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => 'Assistente';

  @override
  String get noTasks => 'Nessuna attività';

  @override
  String get noTasksSubtitle => 'Tocca + per creare la tua prima attività';

  @override
  String get createTask => 'Crea attività';

  @override
  String get editTask => 'Modifica attività';

  @override
  String get deleteTask => 'Elimina attività';

  @override
  String get deleteTaskConfirm =>
      'Sei sicuro di voler eliminare questa attività?';

  @override
  String get title => 'Titolo';

  @override
  String get description => 'Descrizione';

  @override
  String get priority => 'Priorità';

  @override
  String get priorityLow => 'Bassa';

  @override
  String get priorityMedium => 'Media';

  @override
  String get priorityHigh => 'Alta';

  @override
  String get priorityCritical => 'Critica';

  @override
  String get statusTodo => 'Da fare';

  @override
  String get statusInProgress => 'In corso';

  @override
  String get statusDone => 'Completata';

  @override
  String get dueDate => 'Data di scadenza';

  @override
  String get tags => 'Tag';

  @override
  String get subtasks => 'Sotto-attività';

  @override
  String get addSubtask => 'Aggiungi sotto-attività';

  @override
  String get estimatedPomodoros => 'Pomodoro stimati';

  @override
  String get save => 'Salva';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get search => 'Cerca attività...';

  @override
  String get all => 'Tutte';

  @override
  String get today => 'Oggi';

  @override
  String get tomorrow => 'Domani';

  @override
  String get overdue => 'In ritardo';

  @override
  String get pomodoroWork => 'Tempo di concentrazione';

  @override
  String get pomodoroShortBreak => 'Pausa breve';

  @override
  String get pomodoroLongBreak => 'Pausa lunga';

  @override
  String get pomodoroStart => 'Avvia';

  @override
  String get pomodoroPause => 'Pausa';

  @override
  String get pomodoroResume => 'Riprendi';

  @override
  String get pomodoroReset => 'Reimposta';

  @override
  String get pomodoroSkip => 'Salta';

  @override
  String get pomodoroSessions => 'Sessioni';

  @override
  String get pomodoroFocusTime => 'Tempo di concentrazione';

  @override
  String get pomodoroStreak => 'Serie';

  @override
  String get pomodoroSettings => 'Impostazioni timer';

  @override
  String get workDuration => 'Durata del lavoro';

  @override
  String get shortBreakDuration => 'Pausa breve';

  @override
  String get longBreakDuration => 'Pausa lunga';

  @override
  String get sessionsBeforeLongBreak => 'Sessioni prima della pausa lunga';

  @override
  String get autoStartBreaks => 'Avvia le pause automaticamente';

  @override
  String get autoStartWork => 'Avvia il lavoro automaticamente';

  @override
  String get chatPlaceholder => 'Chiedimi quello che vuoi...';

  @override
  String get chatSuggestionSchedule => 'Qual è la mia agenda?';

  @override
  String get chatSuggestionCreate => 'Crea un\'attività';

  @override
  String get chatSuggestionFocus => 'Avvia sessione di concentrazione';

  @override
  String get chatSuggestionSummary => 'Riepilogo della giornata';

  @override
  String get clearChat => 'Cancella chat';

  @override
  String get retry => 'Riprova';

  @override
  String get error => 'Qualcosa è andato storto';

  @override
  String get noInternet => 'Nessuna connessione a internet';

  @override
  String get month => 'Mese';

  @override
  String get week => 'Settimana';

  @override
  String get day => 'Giorno';

  @override
  String get language => 'Lingua';

  @override
  String get systemLanguage => 'Lingua di sistema';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get navFocus => 'Focus';

  @override
  String get navGoals => 'Obiettivi';

  @override
  String get quickAdd => 'Aggiunta rapida';

  @override
  String get quickAddBar => 'Aggiungi un\'attività al volo…';

  @override
  String get quickAddHint => 'Chiamare Jonas venerdì alle 15, urgente';

  @override
  String get quickAddReadByAi =>
      'Letto dall\'IA. Modifica il testo per riprovare.';

  @override
  String get quickAddReadOffline =>
      'Letto offline. Modifica il testo per riprovare.';

  @override
  String get quickAddRead => 'Leggi';

  @override
  String get addTask => 'Aggiungi attività';

  @override
  String get taskSaveFailed => 'Impossibile salvare l\'attività.';

  @override
  String taskAdded(String title) {
    return '\"$title\" aggiunta';
  }

  @override
  String get taskSaved => 'Attività salvata';

  @override
  String get newTask => 'Nuova attività';

  @override
  String get titleRequired => 'Il titolo è obbligatorio';

  @override
  String get status => 'Stato';

  @override
  String dueOn(String date) {
    return 'Scadenza: $date';
  }

  @override
  String get setDueDate => 'Imposta scadenza';

  @override
  String get addTag => 'Aggiungi tag';

  @override
  String get tagName => 'Nome del tag';

  @override
  String get add => 'Aggiungi';

  @override
  String get saveChanges => 'Salva modifiche';

  @override
  String deleteForeverMessage(String title) {
    return '\"$title\" verrà eliminato definitivamente.';
  }

  @override
  String deleteWithSubtasksMessage(String title) {
    return '\"$title\" e tutte le sue sotto-attività verranno eliminati definitivamente.';
  }

  @override
  String get emptyTasksTitle => 'La tua lista è vuota';

  @override
  String get emptyTasksBody =>
      'Aggiungi un\'attività o trova i passi dei tuoi obiettivi in Obiettivi. I passi compaiono qui quando scadono o sono pianificati per oggi.';

  @override
  String get changeStatus => 'Cambia stato';

  @override
  String get greetingNight => 'Ancora in piedi?';

  @override
  String get greetingMorning => 'Buongiorno';

  @override
  String get greetingAfternoon => 'Buon pomeriggio';

  @override
  String get greetingEvening => 'Buonasera';

  @override
  String get focusing => 'In concentrazione';

  @override
  String get paused => 'In pausa';

  @override
  String get breakLabel => 'Pausa';

  @override
  String get startFocus => 'Avvia focus';

  @override
  String doneToday(int count) {
    return 'Completate oggi: $count';
  }

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get niceWork => 'Ottimo lavoro';

  @override
  String get planMyDay => 'Pianifica la giornata';

  @override
  String get planMyDaySubtitle => 'L\'IA riempie il calendario';

  @override
  String get planMyDayPrompt =>
      'Pianifica la mia giornata: inserisci le attività aperte nel calendario, prima le più importanti, con delle pause.';

  @override
  String get planWithAi => 'Pianifica con l\'IA';

  @override
  String planDatePrompt(String date) {
    return 'Pianifica $date: inserisci le attività aperte nel calendario, prima le più importanti, con delle pause.';
  }

  @override
  String get noTasksScheduled => 'Nessuna attività pianificata';

  @override
  String get skipBreak => 'Salta la pausa';

  @override
  String get newSession => 'Nuova sessione';

  @override
  String get selectTask => 'Scegli un\'attività';

  @override
  String get suggestBreakDown => 'Scomponi un obiettivo';

  @override
  String get suggestBreakDownPrompt =>
      'Aiutami a scomporre un obiettivo in passi. Chiedimi qual è l\'obiettivo.';

  @override
  String get suggestNow => 'Cosa dovrei fare adesso?';

  @override
  String get suggestNowPrompt =>
      'Guarda le mie attività e il calendario e dimmi l\'unica cosa da fare adesso.';

  @override
  String get suggestProgress => 'Come sto andando?';

  @override
  String get suggestProgressPrompt =>
      'Riassumi i miei progressi e ciò che è in ritardo.';

  @override
  String get clearChatTitle => 'Cancellare questa chat?';

  @override
  String get clearChatBody =>
      'Le attività e i ricordi salvati vengono mantenuti.';

  @override
  String get clear => 'Cancella';

  @override
  String get aiSettingsAndMemory => 'Impostazioni IA e memoria';

  @override
  String get needApiKey =>
      'Aggiungi una chiave API o scegli Ollama per usare l\'assistente.';

  @override
  String get needApiKeyPhone =>
      'Aggiungi una chiave API per usare l\'assistente.';

  @override
  String get settings => 'Impostazioni';

  @override
  String get chatWelcomeTitle => 'Cosa facciamo?';

  @override
  String get chatWelcomeBody =>
      'Posso pianificare la giornata, scomporre obiettivi, gestire attività e avviare il timer.';

  @override
  String get chatHint => 'Chiedi a FocusFlow…';

  @override
  String get stop => 'Ferma';

  @override
  String get send => 'Invia';

  @override
  String get aiSettings => 'Impostazioni IA';

  @override
  String get provider => 'Fornitore';

  @override
  String get model => 'Modello';

  @override
  String get loadModels => 'Carica i miei modelli';

  @override
  String get customModel => 'Modello personalizzato';

  @override
  String get modelId => 'ID del modello';

  @override
  String get typeModelId => 'Inserisci un ID';

  @override
  String get noModels => 'Il fornitore non ha restituito alcun modello.';

  @override
  String loadModelsFailed(String error) {
    return 'Impossibile caricare i modelli: $error';
  }

  @override
  String get getKey => 'Ottieni una chiave';

  @override
  String get removeKey => 'Rimuovi chiave';

  @override
  String get apiKey => 'Chiave API';

  @override
  String get replaceKey => 'Sostituisci la chiave salvata';

  @override
  String providerApiKey(String provider) {
    return 'Chiave API di $provider';
  }

  @override
  String get runsLocally =>
      'Funziona su questo computer, nessuna chiave necessaria';

  @override
  String get keySaved => 'Chiave salvata';

  @override
  String get noKeyYet => 'Ancora nessuna chiave';

  @override
  String get memory => 'Memoria';

  @override
  String get memoryEmpty => 'Ancora nulla in memoria';

  @override
  String get memoryHint =>
      'Racconta all\'assistente come lavori, ad es. \"Mi concentro meglio prima di mezzogiorno\".';

  @override
  String get forget => 'Dimentica';

  @override
  String get voiceInput => 'Input vocale';

  @override
  String get voiceEnabled => 'Attivo con la tua chiave Groq';

  @override
  String get voiceNeedsKey => 'Aggiungi una chiave Groq gratuita per dettare';

  @override
  String get privacyNote =>
      'Le chiavi sono conservate nel portachiavi di sistema. I tuoi messaggi, le attività consultate dall\'assistente e i fatti memorizzati vengono inviati al fornitore scelto.';

  @override
  String get stopRecording => 'Ferma registrazione';

  @override
  String voiceError(String error) {
    return 'Errore vocale: $error';
  }

  @override
  String get micPermission => 'È necessario il permesso per il microfono';

  @override
  String get recordingNotFound => 'File di registrazione non trovato';

  @override
  String get recordingTooShort =>
      'Registrazione troppo breve. Parla più a lungo.';

  @override
  String transcriptionError(String error) {
    return 'Errore di trascrizione: $error';
  }

  @override
  String get actListTasks => 'Attività consultate';

  @override
  String actAddTask(String title) {
    return 'Aggiungi attività: $title';
  }

  @override
  String actUpdateTask(String title) {
    return 'Aggiorna attività: $title';
  }

  @override
  String get actUpdateATask => 'Aggiorna un\'attività';

  @override
  String actDeleted(String title) {
    return '\"$title\" eliminata';
  }

  @override
  String actDeleteConfirm(String title) {
    return 'Eliminare \"$title\"?';
  }

  @override
  String get actDeleteATask => 'Eliminare un\'attività?';

  @override
  String actCheckedDate(String date) {
    return 'Controllato: $date';
  }

  @override
  String get actCheckedCalendar => 'Calendario controllato';

  @override
  String actPlanDate(int count, String date) {
    return 'Piano $date · blocchi: $count';
  }

  @override
  String actPlanDay(int count) {
    return 'Piano della giornata · blocchi: $count';
  }

  @override
  String actBreakDown(String title) {
    return 'Scomponi: $title';
  }

  @override
  String get actStartTimer => 'Avvia il timer di concentrazione';

  @override
  String get actProgress => 'Progressi controllati';

  @override
  String actRemember(String fact) {
    return 'Ricorda: $fact';
  }

  @override
  String get actForget => 'Dimentica un ricordo';

  @override
  String get untitled => 'Senza titolo';

  @override
  String get taskDeleteFailed =>
      'Impossibile eliminare l\'attività. Forse non esiste più.';

  @override
  String get goal => 'Obiettivo';

  @override
  String get markDone => 'Segna come completata';

  @override
  String get reopenTask => 'Riapri attività';

  @override
  String get editInTasks => 'Modifica in Attività';

  @override
  String get deleteGoal => 'Elimina obiettivo';

  @override
  String get removeTask => 'Rimuovi attività';

  @override
  String get deleteGoalTitle => 'Eliminare l\'obiettivo?';

  @override
  String get removeTaskTitle => 'Rimuovere l\'attività?';

  @override
  String get remove => 'Rimuovi';

  @override
  String get taskName => 'Nome dell\'attività';

  @override
  String completedOf(int completed, int total) {
    return '$completed di $total completate';
  }

  @override
  String get task => 'Attività';

  @override
  String get breakDownWithAi => 'Scomponi con l\'IA';

  @override
  String get goalQuestion => 'Cosa vuoi raggiungere?';

  @override
  String get goalHint => 'Pubblicare il mio EP entro marzo';

  @override
  String get breakDown => 'Scomponi';

  @override
  String breakDownPrompt(String goal) {
    return 'Crea un obiettivo e scomponilo in passi concreti con priorità e stime in pomodori: $goal';
  }

  @override
  String get newGoal => 'Nuovo obiettivo';

  @override
  String get descriptionOptional => 'Descrizione (facoltativa)';

  @override
  String get create => 'Crea';

  @override
  String get createGoal => 'Crea obiettivo';

  @override
  String get goalsEmptyTitle => 'Traccia la tua rotta';

  @override
  String get goalsEmptyBody =>
      'Crea un obiettivo e scomponilo in attività.\nGuarda la tua costellazione illuminarsi.';

  @override
  String get treeHint =>
      'Tocca per espandere/comprimere  •  Tieni premuto per le azioni  •  Trascina per spostare';

  @override
  String get errTimeout =>
      'Richiesta scaduta. Controlla la connessione e riprova.';

  @override
  String get errUnreachable =>
      'Impossibile raggiungere il server. Controlla la connessione a internet (o che Ollama sia in esecuzione).';

  @override
  String get errUnreachablePhone =>
      'Impossibile raggiungere il server. Controlla la connessione a internet.';

  @override
  String errNetwork(String error) {
    return 'Errore di rete: $error';
  }

  @override
  String errKeyRejected(String detail, int status) {
    return 'La chiave API è stata rifiutata ($status): $detail';
  }

  @override
  String errModelNotFound(String detail) {
    return 'Modello o endpoint non trovato: $detail\nScegli un altro modello nelle impostazioni IA.';
  }

  @override
  String errRateLimit(String detail) {
    return 'Limite o quota raggiunti: $detail';
  }

  @override
  String errNoKey(String provider) {
    return 'Ancora nessuna chiave API di $provider. Aggiungila nelle impostazioni IA.';
  }

  @override
  String get errVoiceNoKey =>
      'Aggiungi la tua chiave API Groq gratuita nelle impostazioni IA per usare l\'input vocale. Ottienila su console.groq.com/keys';

  @override
  String get errNoSpeech => 'Nessun parlato rilevato. Riprova.';

  @override
  String get errVoiceKey =>
      'Chiave API Groq non valida. Controlla le impostazioni IA.';

  @override
  String get errTranscription =>
      'Trascrizione non riuscita. Controlla la connessione.';

  @override
  String get timerFocusDone => 'Sessione di concentrazione completata';

  @override
  String get timerBreakDone => 'La pausa è finita';

  @override
  String get reportReply => 'Segnala risposta';

  @override
  String get reportBody =>
      'Lo sviluppatore riceve questa risposta, il nome del modello e la tua nota. Non viene inviato altro.';

  @override
  String get reportNote => 'Cosa non va? (facoltativo)';

  @override
  String get reportSent => 'Segnalazione inviata. Grazie.';

  @override
  String get reportFailed => 'Impossibile inviare la segnalazione. Riprova.';
}

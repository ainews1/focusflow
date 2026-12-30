// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => 'Tâches';

  @override
  String get calendar => 'Calendrier';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => 'Agent';

  @override
  String get noTasks => 'Aucune tâche pour le moment';

  @override
  String get noTasksSubtitle => 'Appuyez sur + pour créer votre première tâche';

  @override
  String get createTask => 'Créer une tâche';

  @override
  String get editTask => 'Modifier la tâche';

  @override
  String get deleteTask => 'Supprimer la tâche';

  @override
  String get deleteTaskConfirm =>
      'Êtes-vous sûr de vouloir supprimer cette tâche ?';

  @override
  String get title => 'Titre';

  @override
  String get description => 'Description';

  @override
  String get priority => 'Priorité';

  @override
  String get priorityLow => 'Basse';

  @override
  String get priorityMedium => 'Moyenne';

  @override
  String get priorityHigh => 'Haute';

  @override
  String get priorityCritical => 'Critique';

  @override
  String get statusTodo => 'À faire';

  @override
  String get statusInProgress => 'En cours';

  @override
  String get statusDone => 'Terminé';

  @override
  String get dueDate => 'Date d\'échéance';

  @override
  String get tags => 'Étiquettes';

  @override
  String get subtasks => 'Sous-tâches';

  @override
  String get addSubtask => 'Ajouter une sous-tâche';

  @override
  String get estimatedPomodoros => 'Pomodoros estimés';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get search => 'Rechercher des tâches...';

  @override
  String get all => 'Toutes';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get tomorrow => 'Demain';

  @override
  String get overdue => 'En retard';

  @override
  String get pomodoroWork => 'Temps de concentration';

  @override
  String get pomodoroShortBreak => 'Pause courte';

  @override
  String get pomodoroLongBreak => 'Pause longue';

  @override
  String get pomodoroStart => 'Démarrer';

  @override
  String get pomodoroPause => 'Pause';

  @override
  String get pomodoroResume => 'Reprendre';

  @override
  String get pomodoroReset => 'Réinitialiser';

  @override
  String get pomodoroSkip => 'Passer';

  @override
  String get pomodoroSessions => 'Sessions';

  @override
  String get pomodoroFocusTime => 'Temps de concentration';

  @override
  String get pomodoroStreak => 'Série';

  @override
  String get pomodoroSettings => 'Réglages du minuteur';

  @override
  String get workDuration => 'Durée de travail';

  @override
  String get shortBreakDuration => 'Pause courte';

  @override
  String get longBreakDuration => 'Pause longue';

  @override
  String get sessionsBeforeLongBreak => 'Sessions avant la pause longue';

  @override
  String get autoStartBreaks => 'Démarrer les pauses automatiquement';

  @override
  String get autoStartWork => 'Démarrer le travail automatiquement';

  @override
  String get chatPlaceholder => 'Posez-moi une question...';

  @override
  String get chatSuggestionSchedule => 'Quel est mon planning ?';

  @override
  String get chatSuggestionCreate => 'Créer une tâche';

  @override
  String get chatSuggestionFocus => 'Lancer une session de concentration';

  @override
  String get chatSuggestionSummary => 'Résumé de la journée';

  @override
  String get clearChat => 'Effacer le chat';

  @override
  String get retry => 'Réessayer';

  @override
  String get error => 'Une erreur est survenue';

  @override
  String get noInternet => 'Pas de connexion internet';

  @override
  String get month => 'Mois';

  @override
  String get week => 'Semaine';

  @override
  String get day => 'Jour';

  @override
  String get language => 'Langue';

  @override
  String get systemLanguage => 'Langue du système';

  @override
  String get theme => 'Thème';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get navFocus => 'Focus';

  @override
  String get navGoals => 'Objectifs';

  @override
  String get quickAdd => 'Ajout rapide';

  @override
  String get quickAddBar => 'Ajouter rapidement une tâche…';

  @override
  String get quickAddHint => 'Appeler Jonas vendredi 15 h, urgent';

  @override
  String get quickAddReadByAi =>
      'Lu par l\'IA. Modifiez le texte pour réessayer.';

  @override
  String get quickAddReadOffline =>
      'Lu hors ligne. Modifiez le texte pour réessayer.';

  @override
  String get quickAddRead => 'Lire';

  @override
  String get addTask => 'Ajouter la tâche';

  @override
  String get taskSaveFailed => 'Impossible d\'enregistrer la tâche.';

  @override
  String taskAdded(String title) {
    return '« $title » ajoutée';
  }

  @override
  String get taskSaved => 'Tâche enregistrée';

  @override
  String get newTask => 'Nouvelle tâche';

  @override
  String get titleRequired => 'Le titre est obligatoire';

  @override
  String get status => 'Statut';

  @override
  String dueOn(String date) {
    return 'Échéance : $date';
  }

  @override
  String get setDueDate => 'Définir une échéance';

  @override
  String get addTag => 'Ajouter une étiquette';

  @override
  String get tagName => 'Nom de l\'étiquette';

  @override
  String get add => 'Ajouter';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String deleteForeverMessage(String title) {
    return '« $title » sera définitivement supprimé.';
  }

  @override
  String deleteWithSubtasksMessage(String title) {
    return '« $title » et toutes ses sous-tâches seront définitivement supprimés.';
  }

  @override
  String get emptyTasksTitle => 'Votre liste est vide';

  @override
  String get emptyTasksBody =>
      'Ajoutez une tâche ou retrouvez les étapes de vos objectifs dans Objectifs. Les étapes apparaissent ici lorsqu\'elles sont dues ou prévues aujourd\'hui.';

  @override
  String get changeStatus => 'Changer le statut';

  @override
  String get greetingNight => 'Encore debout ?';

  @override
  String get greetingMorning => 'Bonjour';

  @override
  String get greetingAfternoon => 'Bon après-midi';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get focusing => 'Concentration en cours';

  @override
  String get paused => 'En pause';

  @override
  String get breakLabel => 'Pause';

  @override
  String get startFocus => 'Se concentrer';

  @override
  String doneToday(int count) {
    return 'Terminées aujourd\'hui : $count';
  }

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get niceWork => 'Beau travail';

  @override
  String get planMyDay => 'Planifier ma journée';

  @override
  String get planMyDaySubtitle => 'L\'IA remplit votre calendrier';

  @override
  String get planMyDayPrompt =>
      'Planifie ma journée : place mes tâches en cours dans le calendrier, les plus importantes d\'abord, avec des pauses.';

  @override
  String get planWithAi => 'Planifier avec l\'IA';

  @override
  String planDatePrompt(String date) {
    return 'Planifie $date : place mes tâches en cours dans le calendrier, les plus importantes d\'abord, avec des pauses.';
  }

  @override
  String get noTasksScheduled => 'Aucune tâche prévue';

  @override
  String get skipBreak => 'Passer la pause';

  @override
  String get newSession => 'Nouvelle session';

  @override
  String get selectTask => 'Choisir une tâche';

  @override
  String get suggestBreakDown => 'Décomposer un objectif';

  @override
  String get suggestBreakDownPrompt =>
      'Aide-moi à décomposer un objectif en étapes. Demande-moi quel est l\'objectif.';

  @override
  String get suggestNow => 'Que dois-je faire maintenant ?';

  @override
  String get suggestNowPrompt =>
      'Regarde mes tâches et mon calendrier et dis-moi la seule chose à faire maintenant.';

  @override
  String get suggestProgress => 'Où en suis-je ?';

  @override
  String get suggestProgressPrompt =>
      'Résume mes progrès et ce qui est en retard.';

  @override
  String get clearChatTitle => 'Effacer cette discussion ?';

  @override
  String get clearChatBody =>
      'Vos tâches et les souvenirs enregistrés sont conservés.';

  @override
  String get clear => 'Effacer';

  @override
  String get aiSettingsAndMemory => 'Réglages de l\'IA et mémoire';

  @override
  String get needApiKey =>
      'Ajoutez une clé API ou choisissez Ollama pour utiliser l\'agent.';

  @override
  String get needApiKeyPhone => 'Ajoutez une clé API pour utiliser l\'agent.';

  @override
  String get settings => 'Réglages';

  @override
  String get chatWelcomeTitle => 'Qu\'est-ce qu\'on fait ?';

  @override
  String get chatWelcomeBody =>
      'Je peux planifier votre journée, décomposer vos objectifs, gérer vos tâches et lancer le minuteur.';

  @override
  String get chatHint => 'Demandez à FocusFlow…';

  @override
  String get stop => 'Arrêter';

  @override
  String get send => 'Envoyer';

  @override
  String get aiSettings => 'Réglages de l\'IA';

  @override
  String get provider => 'Fournisseur';

  @override
  String get model => 'Modèle';

  @override
  String get loadModels => 'Charger mes modèles';

  @override
  String get customModel => 'Modèle personnalisé';

  @override
  String get modelId => 'ID du modèle';

  @override
  String get typeModelId => 'Saisir un ID';

  @override
  String get noModels => 'Le fournisseur n\'a renvoyé aucun modèle.';

  @override
  String loadModelsFailed(String error) {
    return 'Impossible de charger les modèles : $error';
  }

  @override
  String get getKey => 'Obtenir une clé';

  @override
  String get removeKey => 'Supprimer la clé';

  @override
  String get apiKey => 'Clé API';

  @override
  String get replaceKey => 'Remplacer la clé enregistrée';

  @override
  String providerApiKey(String provider) {
    return 'Clé API $provider';
  }

  @override
  String get runsLocally => 'Fonctionne sur cet ordinateur, sans clé';

  @override
  String get keySaved => 'Clé enregistrée';

  @override
  String get noKeyYet => 'Pas encore de clé';

  @override
  String get memory => 'Mémoire';

  @override
  String get memoryEmpty => 'Rien de mémorisé pour le moment';

  @override
  String get memoryHint =>
      'Dites à l\'agent comment vous travaillez, par ex. « Je me concentre mieux le matin ».';

  @override
  String get forget => 'Oublier';

  @override
  String get voiceInput => 'Saisie vocale';

  @override
  String get voiceEnabled => 'Activée avec votre clé Groq';

  @override
  String get voiceNeedsKey => 'Ajoutez une clé Groq gratuite pour dicter';

  @override
  String get privacyNote =>
      'Les clés sont conservées dans le trousseau de votre système. Vos messages, les tâches consultées par l\'agent et les faits mémorisés sont envoyés au fournisseur choisi.';

  @override
  String get stopRecording => 'Arrêter l\'enregistrement';

  @override
  String voiceError(String error) {
    return 'Erreur vocale : $error';
  }

  @override
  String get micPermission => 'Autorisation du microphone requise';

  @override
  String get recordingNotFound => 'Fichier d\'enregistrement introuvable';

  @override
  String get recordingTooShort =>
      'Enregistrement trop court. Parlez plus longtemps.';

  @override
  String transcriptionError(String error) {
    return 'Erreur de transcription : $error';
  }

  @override
  String get actListTasks => 'Vos tâches ont été consultées';

  @override
  String actAddTask(String title) {
    return 'Ajouter la tâche : $title';
  }

  @override
  String actUpdateTask(String title) {
    return 'Mettre à jour la tâche : $title';
  }

  @override
  String get actUpdateATask => 'Mettre à jour une tâche';

  @override
  String actDeleted(String title) {
    return '« $title » supprimée';
  }

  @override
  String actDeleteConfirm(String title) {
    return 'Supprimer « $title » ?';
  }

  @override
  String get actDeleteATask => 'Supprimer une tâche ?';

  @override
  String actCheckedDate(String date) {
    return 'Consulté : $date';
  }

  @override
  String get actCheckedCalendar => 'Calendrier consulté';

  @override
  String actPlanDate(int count, String date) {
    return 'Plan du $date · blocs : $count';
  }

  @override
  String actPlanDay(int count) {
    return 'Plan de la journée · blocs : $count';
  }

  @override
  String actBreakDown(String title) {
    return 'Décomposer : $title';
  }

  @override
  String get actStartTimer => 'Lancer le minuteur de concentration';

  @override
  String get actProgress => 'Vos progrès ont été consultés';

  @override
  String actRemember(String fact) {
    return 'Mémoriser : $fact';
  }

  @override
  String get actForget => 'Oublier un souvenir';

  @override
  String get untitled => 'Sans titre';

  @override
  String get taskDeleteFailed =>
      'Impossible de supprimer cette tâche. Elle n\'existe peut-être plus.';

  @override
  String get goal => 'Objectif';

  @override
  String get markDone => 'Marquer comme terminée';

  @override
  String get reopenTask => 'Rouvrir la tâche';

  @override
  String get editInTasks => 'Modifier dans Tâches';

  @override
  String get deleteGoal => 'Supprimer l\'objectif';

  @override
  String get removeTask => 'Retirer la tâche';

  @override
  String get deleteGoalTitle => 'Supprimer l\'objectif ?';

  @override
  String get removeTaskTitle => 'Retirer la tâche ?';

  @override
  String get remove => 'Retirer';

  @override
  String get taskName => 'Nom de la tâche';

  @override
  String completedOf(int completed, int total) {
    return '$completed sur $total terminées';
  }

  @override
  String get task => 'Tâche';

  @override
  String get breakDownWithAi => 'Décomposer (IA)';

  @override
  String get goalQuestion => 'Que voulez-vous accomplir ?';

  @override
  String get goalHint => 'Sortir mon EP avant mars';

  @override
  String get breakDown => 'Décomposer';

  @override
  String breakDownPrompt(String goal) {
    return 'Crée un objectif et décompose-le en étapes concrètes avec des priorités et des estimations en Pomodoros : $goal';
  }

  @override
  String get newGoal => 'Nouvel objectif';

  @override
  String get descriptionOptional => 'Description (facultatif)';

  @override
  String get create => 'Créer';

  @override
  String get createGoal => 'Créer un objectif';

  @override
  String get goalsEmptyTitle => 'Tracez votre chemin';

  @override
  String get goalsEmptyBody =>
      'Créez un objectif, décomposez-le en tâches.\nRegardez votre constellation s\'illuminer.';

  @override
  String get treeHint =>
      'Touchez pour déplier/replier  •  Appui long pour les actions  •  Glissez pour déplacer';

  @override
  String get errTimeout =>
      'La requête a expiré. Vérifiez votre connexion et réessayez.';

  @override
  String get errUnreachable =>
      'Impossible de joindre le serveur. Vérifiez votre connexion internet (ou qu\'Ollama est lancé).';

  @override
  String get errUnreachablePhone =>
      'Impossible de joindre le serveur. Vérifiez votre connexion internet.';

  @override
  String errNetwork(String error) {
    return 'Erreur réseau : $error';
  }

  @override
  String errKeyRejected(String detail, int status) {
    return 'La clé API a été refusée ($status) : $detail';
  }

  @override
  String errModelNotFound(String detail) {
    return 'Modèle ou point d\'accès introuvable : $detail\nChoisissez un autre modèle dans les réglages de l\'IA.';
  }

  @override
  String errRateLimit(String detail) {
    return 'Limite ou quota atteint : $detail';
  }

  @override
  String errNoKey(String provider) {
    return 'Pas encore de clé API $provider. Ajoutez-en une dans les réglages de l\'IA.';
  }

  @override
  String get errVoiceNoKey =>
      'Ajoutez votre clé API Groq gratuite dans les réglages de l\'IA pour utiliser la saisie vocale. Obtenez-la sur console.groq.com/keys';

  @override
  String get errNoSpeech => 'Aucune parole détectée. Réessayez.';

  @override
  String get errVoiceKey =>
      'Clé API Groq non valide. Vérifiez les réglages de l\'IA.';

  @override
  String get errTranscription =>
      'Échec de la transcription. Vérifiez votre connexion.';

  @override
  String get timerFocusDone => 'Session de concentration terminée';

  @override
  String get timerBreakDone => 'La pause est terminée';

  @override
  String get reportReply => 'Signaler la réponse';

  @override
  String get reportBody =>
      'Le développeur reçoit cette réponse, le nom du modèle et votre note. Rien d’autre n’est envoyé.';

  @override
  String get reportNote => 'Quel est le problème ? (facultatif)';

  @override
  String get reportSent => 'Signalement envoyé. Merci.';

  @override
  String get reportFailed => 'Impossible d’envoyer le signalement. Réessayez.';
}

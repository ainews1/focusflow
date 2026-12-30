// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => 'Tareas';

  @override
  String get calendar => 'Calendario';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => 'Agente';

  @override
  String get noTasks => 'Aún no hay tareas';

  @override
  String get noTasksSubtitle => 'Toca + para crear tu primera tarea';

  @override
  String get createTask => 'Crear tarea';

  @override
  String get editTask => 'Editar tarea';

  @override
  String get deleteTask => 'Eliminar tarea';

  @override
  String get deleteTaskConfirm =>
      '¿Estás seguro de que quieres eliminar esta tarea?';

  @override
  String get title => 'Título';

  @override
  String get description => 'Descripción';

  @override
  String get priority => 'Prioridad';

  @override
  String get priorityLow => 'Baja';

  @override
  String get priorityMedium => 'Media';

  @override
  String get priorityHigh => 'Alta';

  @override
  String get priorityCritical => 'Crítica';

  @override
  String get statusTodo => 'Pendiente';

  @override
  String get statusInProgress => 'En progreso';

  @override
  String get statusDone => 'Hecho';

  @override
  String get dueDate => 'Fecha límite';

  @override
  String get tags => 'Etiquetas';

  @override
  String get subtasks => 'Subtareas';

  @override
  String get addSubtask => 'Añadir subtarea';

  @override
  String get estimatedPomodoros => 'Pomodoros estimados';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get search => 'Buscar tareas...';

  @override
  String get all => 'Todas';

  @override
  String get today => 'Hoy';

  @override
  String get tomorrow => 'Mañana';

  @override
  String get overdue => 'Vencidas';

  @override
  String get pomodoroWork => 'Tiempo de concentración';

  @override
  String get pomodoroShortBreak => 'Descanso corto';

  @override
  String get pomodoroLongBreak => 'Descanso largo';

  @override
  String get pomodoroStart => 'Iniciar';

  @override
  String get pomodoroPause => 'Pausar';

  @override
  String get pomodoroResume => 'Reanudar';

  @override
  String get pomodoroReset => 'Reiniciar';

  @override
  String get pomodoroSkip => 'Saltar';

  @override
  String get pomodoroSessions => 'Sesiones';

  @override
  String get pomodoroFocusTime => 'Tiempo de concentración';

  @override
  String get pomodoroStreak => 'Racha';

  @override
  String get pomodoroSettings => 'Ajustes del temporizador';

  @override
  String get workDuration => 'Duración de trabajo';

  @override
  String get shortBreakDuration => 'Descanso corto';

  @override
  String get longBreakDuration => 'Descanso largo';

  @override
  String get sessionsBeforeLongBreak => 'Sesiones antes del descanso largo';

  @override
  String get autoStartBreaks => 'Iniciar descansos automáticamente';

  @override
  String get autoStartWork => 'Iniciar trabajo automáticamente';

  @override
  String get chatPlaceholder => 'Pregúntame lo que quieras...';

  @override
  String get chatSuggestionSchedule => '¿Cuál es mi agenda?';

  @override
  String get chatSuggestionCreate => 'Crear una tarea';

  @override
  String get chatSuggestionFocus => 'Iniciar sesión de concentración';

  @override
  String get chatSuggestionSummary => 'Resumen del día';

  @override
  String get clearChat => 'Borrar chat';

  @override
  String get retry => 'Reintentar';

  @override
  String get error => 'Algo salió mal';

  @override
  String get noInternet => 'Sin conexión a internet';

  @override
  String get month => 'Mes';

  @override
  String get week => 'Semana';

  @override
  String get day => 'Día';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma del sistema';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get navFocus => 'Enfoque';

  @override
  String get navGoals => 'Objetivos';

  @override
  String get quickAdd => 'Añadir rápido';

  @override
  String get quickAddBar => 'Añadir una tarea rápida…';

  @override
  String get quickAddHint => 'Llamar a Jonas el viernes a las 15:00, urgente';

  @override
  String get quickAddReadByAi =>
      'Leído por la IA. Edita el texto para volver a intentarlo.';

  @override
  String get quickAddReadOffline =>
      'Leído sin conexión. Edita el texto para volver a intentarlo.';

  @override
  String get quickAddRead => 'Leer';

  @override
  String get addTask => 'Añadir tarea';

  @override
  String get taskSaveFailed => 'No se pudo guardar la tarea.';

  @override
  String taskAdded(String title) {
    return '«$title» añadida';
  }

  @override
  String get taskSaved => 'Tarea guardada';

  @override
  String get newTask => 'Nueva tarea';

  @override
  String get titleRequired => 'El título es obligatorio';

  @override
  String get status => 'Estado';

  @override
  String dueOn(String date) {
    return 'Vence: $date';
  }

  @override
  String get setDueDate => 'Fijar fecha límite';

  @override
  String get addTag => 'Añadir etiqueta';

  @override
  String get tagName => 'Nombre de la etiqueta';

  @override
  String get add => 'Añadir';

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String deleteForeverMessage(String title) {
    return '«$title» se eliminará para siempre.';
  }

  @override
  String deleteWithSubtasksMessage(String title) {
    return '«$title» y todas sus subtareas se eliminarán para siempre.';
  }

  @override
  String get emptyTasksTitle => 'No hay nada en tu lista';

  @override
  String get emptyTasksBody =>
      'Añade una tarea o busca los pasos de tus metas en Objetivos. Los pasos aparecen aquí cuando vencen o están programados para hoy.';

  @override
  String get changeStatus => 'Cambiar estado';

  @override
  String get greetingNight => '¿Aún despierto?';

  @override
  String get greetingMorning => 'Buenos días';

  @override
  String get greetingAfternoon => 'Buenas tardes';

  @override
  String get greetingEvening => 'Buenas noches';

  @override
  String get focusing => 'Concentrado';

  @override
  String get paused => 'En pausa';

  @override
  String get breakLabel => 'Descanso';

  @override
  String get startFocus => 'Concentrarse';

  @override
  String doneToday(int count) {
    return 'Hechas hoy: $count';
  }

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get niceWork => 'Buen trabajo';

  @override
  String get planMyDay => 'Planificar mi día';

  @override
  String get planMyDaySubtitle => 'La IA llena tu calendario';

  @override
  String get planMyDayPrompt =>
      'Planifica mi día: programa mis tareas pendientes en el calendario, primero las más importantes, con descansos.';

  @override
  String get planWithAi => 'Planificar con IA';

  @override
  String planDatePrompt(String date) {
    return 'Planifica $date: programa mis tareas pendientes en el calendario, primero las más importantes, con descansos.';
  }

  @override
  String get noTasksScheduled => 'No hay tareas programadas';

  @override
  String get skipBreak => 'Saltar descanso';

  @override
  String get newSession => 'Nueva sesión';

  @override
  String get selectTask => 'Elige una tarea';

  @override
  String get suggestBreakDown => 'Desglosar un objetivo';

  @override
  String get suggestBreakDownPrompt =>
      'Ayúdame a dividir un objetivo en pasos. Pregúntame cuál es el objetivo.';

  @override
  String get suggestNow => '¿Qué debería hacer ahora?';

  @override
  String get suggestNowPrompt =>
      'Mira mis tareas y mi calendario y dime la única cosa que debo hacer ahora.';

  @override
  String get suggestProgress => '¿Cómo voy?';

  @override
  String get suggestProgressPrompt =>
      'Resume mi progreso y lo que está atrasado.';

  @override
  String get clearChatTitle => '¿Borrar este chat?';

  @override
  String get clearChatBody =>
      'Se conservan tus tareas y los recuerdos guardados.';

  @override
  String get clear => 'Borrar';

  @override
  String get aiSettingsAndMemory => 'Ajustes de IA y memoria';

  @override
  String get needApiKey =>
      'Añade una clave API o elige Ollama para usar el agente.';

  @override
  String get needApiKeyPhone => 'Añade una clave API para usar el agente.';

  @override
  String get settings => 'Ajustes';

  @override
  String get chatWelcomeTitle => '¿Qué hacemos?';

  @override
  String get chatWelcomeBody =>
      'Puedo planificar tu día, desglosar objetivos, gestionar tareas e iniciar el temporizador.';

  @override
  String get chatHint => 'Pregunta a FocusFlow…';

  @override
  String get stop => 'Detener';

  @override
  String get send => 'Enviar';

  @override
  String get aiSettings => 'Ajustes de IA';

  @override
  String get provider => 'Proveedor';

  @override
  String get model => 'Modelo';

  @override
  String get loadModels => 'Cargar mis modelos';

  @override
  String get customModel => 'Modelo personalizado';

  @override
  String get modelId => 'ID del modelo';

  @override
  String get typeModelId => 'Escribir un ID';

  @override
  String get noModels => 'El proveedor no devolvió ningún modelo.';

  @override
  String loadModelsFailed(String error) {
    return 'No se pudieron cargar los modelos: $error';
  }

  @override
  String get getKey => 'Obtener una clave';

  @override
  String get removeKey => 'Quitar clave';

  @override
  String get apiKey => 'Clave API';

  @override
  String get replaceKey => 'Reemplazar la clave guardada';

  @override
  String providerApiKey(String provider) {
    return 'Clave API de $provider';
  }

  @override
  String get runsLocally => 'Funciona en este ordenador, sin clave';

  @override
  String get keySaved => 'Clave guardada';

  @override
  String get noKeyYet => 'Aún sin clave';

  @override
  String get memory => 'Memoria';

  @override
  String get memoryEmpty => 'Aún no hay nada guardado';

  @override
  String get memoryHint =>
      'Cuéntale al agente cómo trabajas, p. ej. «Me concentro mejor antes del mediodía».';

  @override
  String get forget => 'Olvidar';

  @override
  String get voiceInput => 'Entrada de voz';

  @override
  String get voiceEnabled => 'Activada con tu clave de Groq';

  @override
  String get voiceNeedsKey => 'Añade una clave gratuita de Groq para dictar';

  @override
  String get privacyNote =>
      'Las claves se guardan en el llavero del sistema. Tus mensajes, las tareas que consulta el agente y los datos recordados se envían al proveedor elegido.';

  @override
  String get stopRecording => 'Detener grabación';

  @override
  String voiceError(String error) {
    return 'Error de voz: $error';
  }

  @override
  String get micPermission => 'Se necesita permiso del micrófono';

  @override
  String get recordingNotFound => 'No se encontró el archivo de grabación';

  @override
  String get recordingTooShort =>
      'Grabación demasiado corta. Habla más tiempo.';

  @override
  String transcriptionError(String error) {
    return 'Error de transcripción: $error';
  }

  @override
  String get actListTasks => 'Revisó tus tareas';

  @override
  String actAddTask(String title) {
    return 'Añadir tarea: $title';
  }

  @override
  String actUpdateTask(String title) {
    return 'Actualizar tarea: $title';
  }

  @override
  String get actUpdateATask => 'Actualizar una tarea';

  @override
  String actDeleted(String title) {
    return '«$title» eliminada';
  }

  @override
  String actDeleteConfirm(String title) {
    return '¿Eliminar «$title»?';
  }

  @override
  String get actDeleteATask => '¿Eliminar una tarea?';

  @override
  String actCheckedDate(String date) {
    return 'Revisado: $date';
  }

  @override
  String get actCheckedCalendar => 'Calendario revisado';

  @override
  String actPlanDate(int count, String date) {
    return 'Plan $date · bloques: $count';
  }

  @override
  String actPlanDay(int count) {
    return 'Plan del día · bloques: $count';
  }

  @override
  String actBreakDown(String title) {
    return 'Desglosar: $title';
  }

  @override
  String get actStartTimer => 'Iniciar temporizador de concentración';

  @override
  String get actProgress => 'Revisó tu progreso';

  @override
  String actRemember(String fact) {
    return 'Recordar: $fact';
  }

  @override
  String get actForget => 'Olvidar un recuerdo';

  @override
  String get untitled => 'Sin título';

  @override
  String get taskDeleteFailed =>
      'No se pudo eliminar la tarea. Puede que ya no exista.';

  @override
  String get goal => 'Objetivo';

  @override
  String get markDone => 'Marcar como hecha';

  @override
  String get reopenTask => 'Reabrir tarea';

  @override
  String get editInTasks => 'Editar en Tareas';

  @override
  String get deleteGoal => 'Eliminar objetivo';

  @override
  String get removeTask => 'Quitar tarea';

  @override
  String get deleteGoalTitle => '¿Eliminar objetivo?';

  @override
  String get removeTaskTitle => '¿Quitar tarea?';

  @override
  String get remove => 'Quitar';

  @override
  String get taskName => 'Nombre de la tarea';

  @override
  String completedOf(int completed, int total) {
    return '$completed de $total completadas';
  }

  @override
  String get task => 'Tarea';

  @override
  String get breakDownWithAi => 'Desglosar con IA';

  @override
  String get goalQuestion => '¿Qué quieres lograr?';

  @override
  String get goalHint => 'Publicar mi EP antes de marzo';

  @override
  String get breakDown => 'Desglosar';

  @override
  String breakDownPrompt(String goal) {
    return 'Crea un objetivo y divídelo en pasos concretos con prioridades y estimaciones en pomodoros: $goal';
  }

  @override
  String get newGoal => 'Nuevo objetivo';

  @override
  String get descriptionOptional => 'Descripción (opcional)';

  @override
  String get create => 'Crear';

  @override
  String get createGoal => 'Crear objetivo';

  @override
  String get goalsEmptyTitle => 'Traza tu camino';

  @override
  String get goalsEmptyBody =>
      'Crea un objetivo y divídelo en tareas.\nMira cómo se ilumina tu constelación.';

  @override
  String get treeHint =>
      'Toca para expandir/contraer  •  Mantén pulsado para acciones  •  Arrastra para mover';

  @override
  String get errTimeout =>
      'La solicitud tardó demasiado. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get errUnreachable =>
      'No se pudo conectar con el servidor. Comprueba tu conexión a internet (o que Ollama esté en marcha).';

  @override
  String get errUnreachablePhone =>
      'No se pudo conectar con el servidor. Comprueba tu conexión a internet.';

  @override
  String errNetwork(String error) {
    return 'Error de red: $error';
  }

  @override
  String errKeyRejected(String detail, int status) {
    return 'La clave API fue rechazada ($status): $detail';
  }

  @override
  String errModelNotFound(String detail) {
    return 'Modelo o endpoint no encontrado: $detail\nElige otro modelo en los ajustes de IA.';
  }

  @override
  String errRateLimit(String detail) {
    return 'Se alcanzó el límite o la cuota: $detail';
  }

  @override
  String errNoKey(String provider) {
    return 'Aún no hay clave API de $provider. Añádela en los ajustes de IA.';
  }

  @override
  String get errVoiceNoKey =>
      'Añade tu clave API gratuita de Groq en los ajustes de IA para usar la entrada de voz. Consíguela en console.groq.com/keys';

  @override
  String get errNoSpeech => 'No se detectó voz. Inténtalo de nuevo.';

  @override
  String get errVoiceKey =>
      'Clave API de Groq no válida. Revisa los ajustes de IA.';

  @override
  String get errTranscription =>
      'Falló la transcripción. Comprueba tu conexión.';

  @override
  String get timerFocusDone => 'Sesión de enfoque completada';

  @override
  String get timerBreakDone => 'El descanso ha terminado';

  @override
  String get reportReply => 'Denunciar respuesta';

  @override
  String get reportBody =>
      'El desarrollador recibe esta respuesta, el nombre del modelo y tu nota. No se envía nada más.';

  @override
  String get reportNote => '¿Qué está mal? (opcional)';

  @override
  String get reportSent => 'Denuncia enviada. Gracias.';

  @override
  String get reportFailed =>
      'No se pudo enviar la denuncia. Inténtalo de nuevo.';
}

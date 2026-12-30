// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => 'Задачи';

  @override
  String get calendar => 'Календарь';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => 'Ассистент';

  @override
  String get noTasks => 'Задач пока нет';

  @override
  String get noTasksSubtitle => 'Нажмите +, чтобы создать первую задачу';

  @override
  String get createTask => 'Создать задачу';

  @override
  String get editTask => 'Редактировать задачу';

  @override
  String get deleteTask => 'Удалить задачу';

  @override
  String get deleteTaskConfirm => 'Вы уверены, что хотите удалить эту задачу?';

  @override
  String get title => 'Название';

  @override
  String get description => 'Описание';

  @override
  String get priority => 'Приоритет';

  @override
  String get priorityLow => 'Низкий';

  @override
  String get priorityMedium => 'Средний';

  @override
  String get priorityHigh => 'Высокий';

  @override
  String get priorityCritical => 'Критический';

  @override
  String get statusTodo => 'К выполнению';

  @override
  String get statusInProgress => 'В работе';

  @override
  String get statusDone => 'Готово';

  @override
  String get dueDate => 'Срок выполнения';

  @override
  String get tags => 'Теги';

  @override
  String get subtasks => 'Подзадачи';

  @override
  String get addSubtask => 'Добавить подзадачу';

  @override
  String get estimatedPomodoros => 'Расчётное количество помодоро';

  @override
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String get search => 'Поиск задач...';

  @override
  String get all => 'Все';

  @override
  String get today => 'Сегодня';

  @override
  String get tomorrow => 'Завтра';

  @override
  String get overdue => 'Просроченные';

  @override
  String get pomodoroWork => 'Время фокуса';

  @override
  String get pomodoroShortBreak => 'Короткий перерыв';

  @override
  String get pomodoroLongBreak => 'Длинный перерыв';

  @override
  String get pomodoroStart => 'Старт';

  @override
  String get pomodoroPause => 'Пауза';

  @override
  String get pomodoroResume => 'Продолжить';

  @override
  String get pomodoroReset => 'Сбросить';

  @override
  String get pomodoroSkip => 'Пропустить';

  @override
  String get pomodoroSessions => 'Сессии';

  @override
  String get pomodoroFocusTime => 'Время фокуса';

  @override
  String get pomodoroStreak => 'Серия';

  @override
  String get pomodoroSettings => 'Настройки таймера';

  @override
  String get workDuration => 'Продолжительность работы';

  @override
  String get shortBreakDuration => 'Короткий перерыв';

  @override
  String get longBreakDuration => 'Длинный перерыв';

  @override
  String get sessionsBeforeLongBreak => 'Сессий до длинного перерыва';

  @override
  String get autoStartBreaks => 'Автоматически начинать перерывы';

  @override
  String get autoStartWork => 'Автоматически начинать работу';

  @override
  String get chatPlaceholder => 'Спросите что угодно...';

  @override
  String get chatSuggestionSchedule => 'Какое у меня расписание?';

  @override
  String get chatSuggestionCreate => 'Создать задачу';

  @override
  String get chatSuggestionFocus => 'Начать сеанс фокуса';

  @override
  String get chatSuggestionSummary => 'Итоги дня';

  @override
  String get clearChat => 'Очистить чат';

  @override
  String get retry => 'Повторить';

  @override
  String get error => 'Что-то пошло не так';

  @override
  String get noInternet => 'Нет подключения к интернету';

  @override
  String get month => 'Месяц';

  @override
  String get week => 'Неделя';

  @override
  String get day => 'День';

  @override
  String get language => 'Язык';

  @override
  String get systemLanguage => 'Язык системы';

  @override
  String get theme => 'Тема';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get navFocus => 'Фокус';

  @override
  String get navGoals => 'Цели';

  @override
  String get quickAdd => 'Быстро добавить';

  @override
  String get quickAddBar => 'Быстро добавить задачу…';

  @override
  String get quickAddHint => 'Позвонить Йонасу в пятницу в 15:00, срочно';

  @override
  String get quickAddReadByAi =>
      'Распознано ИИ. Измените текст, чтобы попробовать снова.';

  @override
  String get quickAddReadOffline =>
      'Распознано офлайн. Измените текст, чтобы попробовать снова.';

  @override
  String get quickAddRead => 'Распознать';

  @override
  String get addTask => 'Добавить задачу';

  @override
  String get taskSaveFailed => 'Не удалось сохранить задачу.';

  @override
  String taskAdded(String title) {
    return 'Добавлено: «$title»';
  }

  @override
  String get taskSaved => 'Задача сохранена';

  @override
  String get newTask => 'Новая задача';

  @override
  String get titleRequired => 'Введите название';

  @override
  String get status => 'Статус';

  @override
  String dueOn(String date) {
    return 'Срок: $date';
  }

  @override
  String get setDueDate => 'Указать срок';

  @override
  String get addTag => 'Добавить тег';

  @override
  String get tagName => 'Название тега';

  @override
  String get add => 'Добавить';

  @override
  String get saveChanges => 'Сохранить изменения';

  @override
  String deleteForeverMessage(String title) {
    return '«$title» будет удалено навсегда.';
  }

  @override
  String deleteWithSubtasksMessage(String title) {
    return '«$title» и все подзадачи будут удалены навсегда.';
  }

  @override
  String get emptyTasksTitle => 'Ваш список пуст';

  @override
  String get emptyTasksBody =>
      'Добавьте задачу или найдите шаги к целям в разделе «Цели». Шаги появляются здесь, когда их срок наступает или они запланированы на сегодня.';

  @override
  String get changeStatus => 'Изменить статус';

  @override
  String get greetingNight => 'Ещё не спите?';

  @override
  String get greetingMorning => 'Доброе утро';

  @override
  String get greetingAfternoon => 'Добрый день';

  @override
  String get greetingEvening => 'Добрый вечер';

  @override
  String get focusing => 'В фокусе';

  @override
  String get paused => 'На паузе';

  @override
  String get breakLabel => 'Перерыв';

  @override
  String get startFocus => 'Начать фокус';

  @override
  String doneToday(int count) {
    return 'Сегодня готово: $count';
  }

  @override
  String minutesShort(int count) {
    return '$count мин';
  }

  @override
  String get niceWork => 'Отличная работа';

  @override
  String get planMyDay => 'Спланировать день';

  @override
  String get planMyDaySubtitle => 'ИИ заполнит календарь';

  @override
  String get planMyDayPrompt =>
      'Спланируй мой день: внеси невыполненные задачи в календарь, сначала самые важные, с перерывами.';

  @override
  String get planWithAi => 'План с ИИ';

  @override
  String planDatePrompt(String date) {
    return 'Спланируй $date: внеси невыполненные задачи в календарь, сначала самые важные, с перерывами.';
  }

  @override
  String get noTasksScheduled => 'Нет запланированных задач';

  @override
  String get skipBreak => 'Пропустить перерыв';

  @override
  String get newSession => 'Новая сессия';

  @override
  String get selectTask => 'Выберите задачу';

  @override
  String get suggestBreakDown => 'Разбить цель на шаги';

  @override
  String get suggestBreakDownPrompt =>
      'Помоги разбить цель на шаги. Спроси, какая у меня цель.';

  @override
  String get suggestNow => 'Что мне делать сейчас?';

  @override
  String get suggestNowPrompt =>
      'Посмотри мои задачи и календарь и назови одно дело, которым стоит заняться сейчас.';

  @override
  String get suggestProgress => 'Как мои успехи?';

  @override
  String get suggestProgressPrompt =>
      'Подведи итог моего прогресса и скажи, что просрочено.';

  @override
  String get clearChatTitle => 'Очистить этот чат?';

  @override
  String get clearChatBody => 'Задачи и сохранённые воспоминания останутся.';

  @override
  String get clear => 'Очистить';

  @override
  String get aiSettingsAndMemory => 'Настройки ИИ и память';

  @override
  String get needApiKey =>
      'Чтобы пользоваться ассистентом, добавьте API-ключ или выберите Ollama.';

  @override
  String get needApiKeyPhone =>
      'Чтобы пользоваться ассистентом, добавьте API-ключ.';

  @override
  String get settings => 'Настройки';

  @override
  String get chatWelcomeTitle => 'Чем займёмся?';

  @override
  String get chatWelcomeBody =>
      'Я могу спланировать день, разбить цели на шаги, управлять задачами и запустить таймер.';

  @override
  String get chatHint => 'Спросите FocusFlow…';

  @override
  String get stop => 'Остановить';

  @override
  String get send => 'Отправить';

  @override
  String get aiSettings => 'Настройки ИИ';

  @override
  String get provider => 'Провайдер';

  @override
  String get model => 'Модель';

  @override
  String get loadModels => 'Загрузить мои модели';

  @override
  String get customModel => 'Другая модель';

  @override
  String get modelId => 'ID модели';

  @override
  String get typeModelId => 'Ввести ID';

  @override
  String get noModels => 'Провайдер не вернул ни одной модели.';

  @override
  String loadModelsFailed(String error) {
    return 'Не удалось загрузить модели: $error';
  }

  @override
  String get getKey => 'Получить ключ';

  @override
  String get removeKey => 'Удалить ключ';

  @override
  String get apiKey => 'API-ключ';

  @override
  String get replaceKey => 'Заменить сохранённый ключ';

  @override
  String providerApiKey(String provider) {
    return 'API-ключ $provider';
  }

  @override
  String get runsLocally => 'Работает на этом компьютере, ключ не нужен';

  @override
  String get keySaved => 'Ключ сохранён';

  @override
  String get noKeyYet => 'Ключа пока нет';

  @override
  String get memory => 'Память';

  @override
  String get memoryEmpty => 'Пока ничего не запомнено';

  @override
  String get memoryHint =>
      'Расскажите ассистенту, как вы работаете, например: «Лучше всего я сосредоточен до полудня».';

  @override
  String get forget => 'Забыть';

  @override
  String get voiceInput => 'Голосовой ввод';

  @override
  String get voiceEnabled => 'Включено с вашим ключом Groq';

  @override
  String get voiceNeedsKey => 'Добавьте бесплатный ключ Groq для диктовки';

  @override
  String get privacyNote =>
      'Ключи хранятся в системном хранилище ключей. Ваши сообщения, просматриваемые ассистентом задачи и запомненные факты отправляются выбранному провайдеру.';

  @override
  String get stopRecording => 'Остановить запись';

  @override
  String voiceError(String error) {
    return 'Ошибка голосового ввода: $error';
  }

  @override
  String get micPermission => 'Нужен доступ к микрофону';

  @override
  String get recordingNotFound => 'Файл записи не найден';

  @override
  String get recordingTooShort => 'Запись слишком короткая. Говорите дольше.';

  @override
  String transcriptionError(String error) {
    return 'Ошибка расшифровки: $error';
  }

  @override
  String get actListTasks => 'Просмотрены ваши задачи';

  @override
  String actAddTask(String title) {
    return 'Добавить задачу: $title';
  }

  @override
  String actUpdateTask(String title) {
    return 'Обновить задачу: $title';
  }

  @override
  String get actUpdateATask => 'Обновить задачу';

  @override
  String actDeleted(String title) {
    return 'Удалено: «$title»';
  }

  @override
  String actDeleteConfirm(String title) {
    return 'Удалить «$title»?';
  }

  @override
  String get actDeleteATask => 'Удалить задачу?';

  @override
  String actCheckedDate(String date) {
    return 'Проверено: $date';
  }

  @override
  String get actCheckedCalendar => 'Календарь проверен';

  @override
  String actPlanDate(int count, String date) {
    return 'План на $date · блоков: $count';
  }

  @override
  String actPlanDay(int count) {
    return 'План дня · блоков: $count';
  }

  @override
  String actBreakDown(String title) {
    return 'Разбить на шаги: $title';
  }

  @override
  String get actStartTimer => 'Запустить таймер фокуса';

  @override
  String get actProgress => 'Проверен ваш прогресс';

  @override
  String actRemember(String fact) {
    return 'Запомнить: $fact';
  }

  @override
  String get actForget => 'Забыть воспоминание';

  @override
  String get untitled => 'Без названия';

  @override
  String get taskDeleteFailed =>
      'Не удалось удалить задачу. Возможно, её уже нет.';

  @override
  String get goal => 'Цель';

  @override
  String get markDone => 'Отметить как выполненное';

  @override
  String get reopenTask => 'Открыть задачу снова';

  @override
  String get editInTasks => 'Изменить в задачах';

  @override
  String get deleteGoal => 'Удалить цель';

  @override
  String get removeTask => 'Убрать задачу';

  @override
  String get deleteGoalTitle => 'Удалить цель?';

  @override
  String get removeTaskTitle => 'Убрать задачу?';

  @override
  String get remove => 'Убрать';

  @override
  String get taskName => 'Название задачи';

  @override
  String completedOf(int completed, int total) {
    return 'Выполнено $completed из $total';
  }

  @override
  String get task => 'Задача';

  @override
  String get breakDownWithAi => 'Разбить с ИИ';

  @override
  String get goalQuestion => 'Чего вы хотите достичь?';

  @override
  String get goalHint => 'Выпустить свой EP к марту';

  @override
  String get breakDown => 'Разбить';

  @override
  String breakDownPrompt(String goal) {
    return 'Создай цель и разбей её на конкретные шаги с приоритетами и оценкой в помодоро: $goal';
  }

  @override
  String get newGoal => 'Новая цель';

  @override
  String get descriptionOptional => 'Описание (необязательно)';

  @override
  String get create => 'Создать';

  @override
  String get createGoal => 'Создать цель';

  @override
  String get goalsEmptyTitle => 'Проложите свой путь';

  @override
  String get goalsEmptyBody =>
      'Создайте цель, разбейте её на задачи.\nСмотрите, как загорается ваше созвездие.';

  @override
  String get treeHint =>
      'Нажмите, чтобы развернуть/свернуть  •  Удерживайте для действий  •  Тяните для перемещения';

  @override
  String get errTimeout =>
      'Время ожидания истекло. Проверьте подключение и попробуйте снова.';

  @override
  String get errUnreachable =>
      'Сервер недоступен. Проверьте подключение к интернету (или запущен ли Ollama).';

  @override
  String get errUnreachablePhone =>
      'Сервер недоступен. Проверьте подключение к интернету.';

  @override
  String errNetwork(String error) {
    return 'Ошибка сети: $error';
  }

  @override
  String errKeyRejected(String detail, int status) {
    return 'API-ключ отклонён ($status): $detail';
  }

  @override
  String errModelNotFound(String detail) {
    return 'Модель или адрес не найдены: $detail\nВыберите другую модель в настройках ИИ.';
  }

  @override
  String errRateLimit(String detail) {
    return 'Достигнут лимит запросов или квота: $detail';
  }

  @override
  String errNoKey(String provider) {
    return 'Нет API-ключа $provider. Добавьте его в настройках ИИ.';
  }

  @override
  String get errVoiceNoKey =>
      'Чтобы использовать голосовой ввод, добавьте бесплатный API-ключ Groq в настройках ИИ. Получить: console.groq.com/keys';

  @override
  String get errNoSpeech => 'Речь не распознана. Попробуйте снова.';

  @override
  String get errVoiceKey => 'Неверный API-ключ Groq. Проверьте настройки ИИ.';

  @override
  String get errTranscription =>
      'Не удалось расшифровать запись. Проверьте подключение.';

  @override
  String get timerFocusDone => 'Сеанс фокусировки завершён';

  @override
  String get timerBreakDone => 'Перерыв окончен';

  @override
  String get reportReply => 'Пожаловаться на ответ';

  @override
  String get reportBody =>
      'Разработчик получит этот ответ, название модели и ваш комментарий. Больше ничего не отправляется.';

  @override
  String get reportNote => 'Что не так? (необязательно)';

  @override
  String get reportSent => 'Жалоба отправлена. Спасибо.';

  @override
  String get reportFailed => 'Не удалось отправить жалобу. Попробуйте ещё раз.';
}

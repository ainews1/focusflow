// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => '任务';

  @override
  String get calendar => '日历';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => '助手';

  @override
  String get noTasks => '暂无任务';

  @override
  String get noTasksSubtitle => '点击 + 创建你的第一个任务';

  @override
  String get createTask => '创建任务';

  @override
  String get editTask => '编辑任务';

  @override
  String get deleteTask => '删除任务';

  @override
  String get deleteTaskConfirm => '确定要删除这个任务吗？';

  @override
  String get title => '标题';

  @override
  String get description => '描述';

  @override
  String get priority => '优先级';

  @override
  String get priorityLow => '低';

  @override
  String get priorityMedium => '中';

  @override
  String get priorityHigh => '高';

  @override
  String get priorityCritical => '紧急';

  @override
  String get statusTodo => '待办';

  @override
  String get statusInProgress => '进行中';

  @override
  String get statusDone => '已完成';

  @override
  String get dueDate => '截止日期';

  @override
  String get tags => '标签';

  @override
  String get subtasks => '子任务';

  @override
  String get addSubtask => '添加子任务';

  @override
  String get estimatedPomodoros => '预计番茄钟数';

  @override
  String get save => '保存';

  @override
  String get cancel => '取消';

  @override
  String get delete => '删除';

  @override
  String get search => '搜索任务...';

  @override
  String get all => '全部';

  @override
  String get today => '今天';

  @override
  String get tomorrow => '明天';

  @override
  String get overdue => '已逾期';

  @override
  String get pomodoroWork => '专注时间';

  @override
  String get pomodoroShortBreak => '短休息';

  @override
  String get pomodoroLongBreak => '长休息';

  @override
  String get pomodoroStart => '开始';

  @override
  String get pomodoroPause => '暂停';

  @override
  String get pomodoroResume => '继续';

  @override
  String get pomodoroReset => '重置';

  @override
  String get pomodoroSkip => '跳过';

  @override
  String get pomodoroSessions => '次数';

  @override
  String get pomodoroFocusTime => '专注时间';

  @override
  String get pomodoroStreak => '连续完成';

  @override
  String get pomodoroSettings => '计时器设置';

  @override
  String get workDuration => '工作时长';

  @override
  String get shortBreakDuration => '短休息时长';

  @override
  String get longBreakDuration => '长休息时长';

  @override
  String get sessionsBeforeLongBreak => '长休息前的次数';

  @override
  String get autoStartBreaks => '自动开始休息';

  @override
  String get autoStartWork => '自动开始工作';

  @override
  String get chatPlaceholder => '随便问我...';

  @override
  String get chatSuggestionSchedule => '我的日程是什么？';

  @override
  String get chatSuggestionCreate => '创建一个任务';

  @override
  String get chatSuggestionFocus => '开始专注';

  @override
  String get chatSuggestionSummary => '总结今天';

  @override
  String get clearChat => '清空聊天';

  @override
  String get retry => '重试';

  @override
  String get error => '出了点问题';

  @override
  String get noInternet => '没有网络连接';

  @override
  String get month => '月';

  @override
  String get week => '周';

  @override
  String get day => '日';

  @override
  String get language => '语言';

  @override
  String get systemLanguage => '跟随系统';

  @override
  String get theme => '主题';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get navFocus => '专注';

  @override
  String get navGoals => '目标';

  @override
  String get quickAdd => '快速添加';

  @override
  String get quickAddBar => '快速添加任务…';

  @override
  String get quickAddHint => '周五下午3点给乔纳斯打电话，紧急';

  @override
  String get quickAddReadByAi => '由 AI 识别。修改文字可重试。';

  @override
  String get quickAddReadOffline => '离线识别。修改文字可重试。';

  @override
  String get quickAddRead => '识别';

  @override
  String get addTask => '添加任务';

  @override
  String get taskSaveFailed => '无法保存任务。';

  @override
  String taskAdded(String title) {
    return '已添加“$title”';
  }

  @override
  String get taskSaved => '任务已保存';

  @override
  String get newTask => '新任务';

  @override
  String get titleRequired => '请输入标题';

  @override
  String get status => '状态';

  @override
  String dueOn(String date) {
    return '截止：$date';
  }

  @override
  String get setDueDate => '设置截止日期';

  @override
  String get addTag => '添加标签';

  @override
  String get tagName => '标签名称';

  @override
  String get add => '添加';

  @override
  String get saveChanges => '保存更改';

  @override
  String deleteForeverMessage(String title) {
    return '“$title”将被永久删除。';
  }

  @override
  String deleteWithSubtasksMessage(String title) {
    return '“$title”及其所有子任务将被永久删除。';
  }

  @override
  String get emptyTasksTitle => '你的清单是空的';

  @override
  String get emptyTasksBody => '添加一个任务，或在“目标”中查看目标步骤。步骤到期或安排在今天时会显示在这里。';

  @override
  String get changeStatus => '更改状态';

  @override
  String get greetingNight => '还没睡？';

  @override
  String get greetingMorning => '早上好';

  @override
  String get greetingAfternoon => '下午好';

  @override
  String get greetingEvening => '晚上好';

  @override
  String get focusing => '专注中';

  @override
  String get paused => '已暂停';

  @override
  String get breakLabel => '休息';

  @override
  String get startFocus => '开始专注';

  @override
  String doneToday(int count) {
    return '今天完成 $count 次';
  }

  @override
  String minutesShort(int count) {
    return '$count 分钟';
  }

  @override
  String get niceWork => '干得好';

  @override
  String get planMyDay => '规划我的一天';

  @override
  String get planMyDaySubtitle => 'AI 填写你的日历';

  @override
  String get planMyDayPrompt => '规划我的一天：把未完成的任务排进日历，最重要的优先，并留出休息时间。';

  @override
  String get planWithAi => '用 AI 规划';

  @override
  String planDatePrompt(String date) {
    return '规划 $date：把未完成的任务排进日历，最重要的优先，并留出休息时间。';
  }

  @override
  String get noTasksScheduled => '没有安排任务';

  @override
  String get skipBreak => '跳过休息';

  @override
  String get newSession => '新的专注';

  @override
  String get selectTask => '选择任务';

  @override
  String get suggestBreakDown => '拆解一个目标';

  @override
  String get suggestBreakDownPrompt => '帮我把一个目标拆成步骤。请先问我目标是什么。';

  @override
  String get suggestNow => '我现在该做什么？';

  @override
  String get suggestNowPrompt => '看看我的任务和日历，告诉我现在最该做的一件事。';

  @override
  String get suggestProgress => '我进展如何？';

  @override
  String get suggestProgressPrompt => '总结我的进展以及哪些已经逾期。';

  @override
  String get clearChatTitle => '清空此对话？';

  @override
  String get clearChatBody => '你的任务和已保存的记忆会保留。';

  @override
  String get clear => '清空';

  @override
  String get aiSettingsAndMemory => 'AI 设置与记忆';

  @override
  String get needApiKey => '添加 API 密钥或选择 Ollama 即可使用助手。';

  @override
  String get needApiKeyPhone => '添加 API 密钥即可使用助手。';

  @override
  String get settings => '设置';

  @override
  String get chatWelcomeTitle => '我们做点什么？';

  @override
  String get chatWelcomeBody => '我可以规划你的一天、拆解目标、管理任务并启动计时器。';

  @override
  String get chatHint => '问问 FocusFlow…';

  @override
  String get stop => '停止';

  @override
  String get send => '发送';

  @override
  String get aiSettings => 'AI 设置';

  @override
  String get provider => '服务商';

  @override
  String get model => '模型';

  @override
  String get loadModels => '加载我的模型';

  @override
  String get customModel => '自定义模型';

  @override
  String get modelId => '模型 ID';

  @override
  String get typeModelId => '输入 ID';

  @override
  String get noModels => '服务商没有返回任何模型。';

  @override
  String loadModelsFailed(String error) {
    return '无法加载模型：$error';
  }

  @override
  String get getKey => '获取密钥';

  @override
  String get removeKey => '移除密钥';

  @override
  String get apiKey => 'API 密钥';

  @override
  String get replaceKey => '替换已保存的密钥';

  @override
  String providerApiKey(String provider) {
    return '$provider API 密钥';
  }

  @override
  String get runsLocally => '在本机运行，无需密钥';

  @override
  String get keySaved => '密钥已保存';

  @override
  String get noKeyYet => '尚无密钥';

  @override
  String get memory => '记忆';

  @override
  String get memoryEmpty => '还没有记住任何内容';

  @override
  String get memoryHint => '告诉助手你的工作习惯，例如“我上午最专注”。';

  @override
  String get forget => '忘记';

  @override
  String get voiceInput => '语音输入';

  @override
  String get voiceEnabled => '已使用你的 Groq 密钥启用';

  @override
  String get voiceNeedsKey => '添加免费的 Groq 密钥即可口述';

  @override
  String get privacyNote => '密钥保存在系统钥匙串中。你的消息、助手查询的任务以及记住的信息会发送给所选服务商。';

  @override
  String get stopRecording => '停止录音';

  @override
  String voiceError(String error) {
    return '语音错误：$error';
  }

  @override
  String get micPermission => '需要麦克风权限';

  @override
  String get recordingNotFound => '找不到录音文件';

  @override
  String get recordingTooShort => '录音太短，请多说一些。';

  @override
  String transcriptionError(String error) {
    return '转写错误：$error';
  }

  @override
  String get actListTasks => '查看了你的任务';

  @override
  String actAddTask(String title) {
    return '添加任务：$title';
  }

  @override
  String actUpdateTask(String title) {
    return '更新任务：$title';
  }

  @override
  String get actUpdateATask => '更新一个任务';

  @override
  String actDeleted(String title) {
    return '已删除“$title”';
  }

  @override
  String actDeleteConfirm(String title) {
    return '删除“$title”？';
  }

  @override
  String get actDeleteATask => '删除一个任务？';

  @override
  String actCheckedDate(String date) {
    return '查看了 $date';
  }

  @override
  String get actCheckedCalendar => '查看了日历';

  @override
  String actPlanDate(int count, String date) {
    return '规划 $date · 时间段：$count';
  }

  @override
  String actPlanDay(int count) {
    return '规划当天 · 时间段：$count';
  }

  @override
  String actBreakDown(String title) {
    return '拆解：$title';
  }

  @override
  String get actStartTimer => '启动专注计时器';

  @override
  String get actProgress => '查看了你的进展';

  @override
  String actRemember(String fact) {
    return '记住：$fact';
  }

  @override
  String get actForget => '忘记一条记忆';

  @override
  String get untitled => '无标题';

  @override
  String get taskDeleteFailed => '无法删除该任务，它可能已不存在。';

  @override
  String get goal => '目标';

  @override
  String get markDone => '标记为完成';

  @override
  String get reopenTask => '重新打开任务';

  @override
  String get editInTasks => '在任务中编辑';

  @override
  String get deleteGoal => '删除目标';

  @override
  String get removeTask => '移除任务';

  @override
  String get deleteGoalTitle => '删除目标？';

  @override
  String get removeTaskTitle => '移除任务？';

  @override
  String get remove => '移除';

  @override
  String get taskName => '任务名称';

  @override
  String completedOf(int completed, int total) {
    return '已完成 $completed/$total';
  }

  @override
  String get task => '任务';

  @override
  String get breakDownWithAi => '用 AI 拆解';

  @override
  String get goalQuestion => '你想实现什么？';

  @override
  String get goalHint => '在三月前发布我的 EP';

  @override
  String get breakDown => '拆解';

  @override
  String breakDownPrompt(String goal) {
    return '创建一个目标，并拆成具体步骤，标注优先级和预计番茄钟数：$goal';
  }

  @override
  String get newGoal => '新目标';

  @override
  String get descriptionOptional => '描述（可选）';

  @override
  String get create => '创建';

  @override
  String get createGoal => '创建目标';

  @override
  String get goalsEmptyTitle => '规划你的道路';

  @override
  String get goalsEmptyBody => '创建目标，拆成任务。\n看着你的星座逐渐点亮。';

  @override
  String get treeHint => '点按展开/收起  •  长按显示操作  •  拖动以移动';

  @override
  String get errTimeout => '请求超时。请检查网络后重试。';

  @override
  String get errUnreachable => '无法连接服务器。请检查网络连接（或确认 Ollama 正在运行）。';

  @override
  String get errUnreachablePhone => '无法连接服务器。请检查网络连接。';

  @override
  String errNetwork(String error) {
    return '网络错误：$error';
  }

  @override
  String errKeyRejected(String detail, int status) {
    return 'API 密钥被拒绝（$status）：$detail';
  }

  @override
  String errModelNotFound(String detail) {
    return '找不到模型或接口：$detail\n请在 AI 设置中选择其他模型。';
  }

  @override
  String errRateLimit(String detail) {
    return '已达到速率限制或配额：$detail';
  }

  @override
  String errNoKey(String provider) {
    return '尚无 $provider API 密钥。请在 AI 设置中添加。';
  }

  @override
  String get errVoiceNoKey =>
      '在 AI 设置中添加免费的 Groq API 密钥即可使用语音输入。获取地址：console.groq.com/keys';

  @override
  String get errNoSpeech => '未检测到语音，请重试。';

  @override
  String get errVoiceKey => 'Groq API 密钥无效。请检查 AI 设置。';

  @override
  String get errTranscription => '转写失败。请检查网络连接。';

  @override
  String get timerFocusDone => '专注时段已完成';

  @override
  String get timerBreakDone => '休息结束';

  @override
  String get reportReply => '举报回复';

  @override
  String get reportBody => '开发者会收到此回复、模型名称和您的备注，不会发送其他内容。';

  @override
  String get reportNote => '有什么问题？（可选）';

  @override
  String get reportSent => '举报已发送，谢谢。';

  @override
  String get reportFailed => '无法发送举报，请重试。';
}

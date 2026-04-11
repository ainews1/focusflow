// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => 'タスク';

  @override
  String get calendar => 'カレンダー';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => 'エージェント';

  @override
  String get noTasks => 'タスクはまだありません';

  @override
  String get noTasksSubtitle => '＋をタップして最初のタスクを作成しましょう';

  @override
  String get createTask => 'タスクを作成';

  @override
  String get editTask => 'タスクを編集';

  @override
  String get deleteTask => 'タスクを削除';

  @override
  String get deleteTaskConfirm => 'このタスクを削除してもよろしいですか？';

  @override
  String get title => 'タイトル';

  @override
  String get description => '説明';

  @override
  String get priority => '優先度';

  @override
  String get priorityLow => '低';

  @override
  String get priorityMedium => '中';

  @override
  String get priorityHigh => '高';

  @override
  String get priorityCritical => '緊急';

  @override
  String get statusTodo => '未着手';

  @override
  String get statusInProgress => '進行中';

  @override
  String get statusDone => '完了';

  @override
  String get dueDate => '期限';

  @override
  String get tags => 'タグ';

  @override
  String get subtasks => 'サブタスク';

  @override
  String get addSubtask => 'サブタスクを追加';

  @override
  String get estimatedPomodoros => '見積もりポモドーロ数';

  @override
  String get save => '保存';

  @override
  String get cancel => 'キャンセル';

  @override
  String get delete => '削除';

  @override
  String get search => 'タスクを検索...';

  @override
  String get all => 'すべて';

  @override
  String get today => '今日';

  @override
  String get tomorrow => '明日';

  @override
  String get overdue => '期限超過';

  @override
  String get pomodoroWork => '集中タイム';

  @override
  String get pomodoroShortBreak => '小休憩';

  @override
  String get pomodoroLongBreak => '大休憩';

  @override
  String get pomodoroStart => '開始';

  @override
  String get pomodoroPause => '一時停止';

  @override
  String get pomodoroResume => '再開';

  @override
  String get pomodoroReset => 'リセット';

  @override
  String get pomodoroSkip => 'スキップ';

  @override
  String get pomodoroSessions => 'セッション';

  @override
  String get pomodoroFocusTime => '集中タイム';

  @override
  String get pomodoroStreak => '連続記録';

  @override
  String get pomodoroSettings => 'タイマー設定';

  @override
  String get workDuration => '作業時間';

  @override
  String get shortBreakDuration => '小休憩';

  @override
  String get longBreakDuration => '大休憩';

  @override
  String get sessionsBeforeLongBreak => '大休憩までのセッション数';

  @override
  String get autoStartBreaks => '休憩を自動開始';

  @override
  String get autoStartWork => '作業を自動開始';

  @override
  String get chatPlaceholder => '何でも聞いてください...';

  @override
  String get chatSuggestionSchedule => '今日の予定は？';

  @override
  String get chatSuggestionCreate => 'タスクを作成';

  @override
  String get chatSuggestionFocus => '集中セッションを開始';

  @override
  String get chatSuggestionSummary => '今日のまとめ';

  @override
  String get clearChat => 'チャットを消去';

  @override
  String get retry => '再試行';

  @override
  String get error => '問題が発生しました';

  @override
  String get noInternet => 'インターネット接続がありません';

  @override
  String get month => '月';

  @override
  String get week => '週';

  @override
  String get day => '日';
}

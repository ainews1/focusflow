// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'FocusFlow';

  @override
  String get tasks => '작업';

  @override
  String get calendar => '캘린더';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get agent => '에이전트';

  @override
  String get noTasks => '아직 작업이 없습니다';

  @override
  String get noTasksSubtitle => '+를 눌러 첫 번째 작업을 만들어 보세요';

  @override
  String get createTask => '작업 만들기';

  @override
  String get editTask => '작업 수정';

  @override
  String get deleteTask => '작업 삭제';

  @override
  String get deleteTaskConfirm => '이 작업을 삭제하시겠습니까?';

  @override
  String get title => '제목';

  @override
  String get description => '설명';

  @override
  String get priority => '우선순위';

  @override
  String get priorityLow => '낮음';

  @override
  String get priorityMedium => '보통';

  @override
  String get priorityHigh => '높음';

  @override
  String get priorityCritical => '긴급';

  @override
  String get statusTodo => '할 일';

  @override
  String get statusInProgress => '진행 중';

  @override
  String get statusDone => '완료';

  @override
  String get dueDate => '마감일';

  @override
  String get tags => '태그';

  @override
  String get subtasks => '하위 작업';

  @override
  String get addSubtask => '하위 작업 추가';

  @override
  String get estimatedPomodoros => '예상 뽀모도로 수';

  @override
  String get save => '저장';

  @override
  String get cancel => '취소';

  @override
  String get delete => '삭제';

  @override
  String get search => '작업 검색...';

  @override
  String get all => '전체';

  @override
  String get today => '오늘';

  @override
  String get tomorrow => '내일';

  @override
  String get overdue => '기한 초과';

  @override
  String get pomodoroWork => '집중 시간';

  @override
  String get pomodoroShortBreak => '짧은 휴식';

  @override
  String get pomodoroLongBreak => '긴 휴식';

  @override
  String get pomodoroStart => '시작';

  @override
  String get pomodoroPause => '일시정지';

  @override
  String get pomodoroResume => '재개';

  @override
  String get pomodoroReset => '초기화';

  @override
  String get pomodoroSkip => '건너뛰기';

  @override
  String get pomodoroSessions => '세션';

  @override
  String get pomodoroFocusTime => '집중 시간';

  @override
  String get pomodoroStreak => '연속 기록';

  @override
  String get pomodoroSettings => '타이머 설정';

  @override
  String get workDuration => '작업 시간';

  @override
  String get shortBreakDuration => '짧은 휴식';

  @override
  String get longBreakDuration => '긴 휴식';

  @override
  String get sessionsBeforeLongBreak => '긴 휴식까지 남은 세션 수';

  @override
  String get autoStartBreaks => '휴식 자동 시작';

  @override
  String get autoStartWork => '작업 자동 시작';

  @override
  String get chatPlaceholder => '무엇이든 물어보세요...';

  @override
  String get chatSuggestionSchedule => '오늘 일정이 뭐야?';

  @override
  String get chatSuggestionCreate => '작업 만들기';

  @override
  String get chatSuggestionFocus => '집중 세션 시작';

  @override
  String get chatSuggestionSummary => '오늘 요약';

  @override
  String get clearChat => '채팅 지우기';

  @override
  String get retry => '다시 시도';

  @override
  String get error => '문제가 발생했습니다';

  @override
  String get noInternet => '인터넷에 연결되어 있지 않습니다';

  @override
  String get month => '월';

  @override
  String get week => '주';

  @override
  String get day => '일';
}

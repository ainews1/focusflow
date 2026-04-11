abstract final class AppConstants {
  static const appName = 'FocusFlow';

  // Pomodoro defaults
  static const defaultWorkDuration = Duration(minutes: 25);
  static const defaultShortBreak = Duration(minutes: 5);
  static const defaultLongBreak = Duration(minutes: 15);
  static const sessionsBeforeLongBreak = 4;

  // Calendar
  static const calendarStartHour = 6;
  static const calendarEndHour = 23;
  static const timeSlotHeight = 60.0;

  // Chat
  static const maxChatHistory = 50;
  static const chatStreamTimeout = Duration(seconds: 30);

  // Animation
  static const defaultAnimationDuration = Duration(milliseconds: 300);
  static const fastAnimationDuration = Duration(milliseconds: 150);

  // Pagination
  static const defaultPageSize = 20;
}

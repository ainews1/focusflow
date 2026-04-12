import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focusflow/core/database/app_database.dart';
import 'package:focusflow/features/task/data/datasources/task_local_datasource.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_api_service.dart';
import 'package:focusflow/features/agent_chat/data/datasources/whisper_service.dart';
import 'package:focusflow/features/pomodoro/data/datasources/pomodoro_local_datasource.dart';

@module
abstract class RegisterServicesModule {
  @preResolve
  Future<SharedPreferences> get sharedPreferences =>
      SharedPreferences.getInstance();

  @lazySingleton
  Dio get dio => Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 90),
      ));

  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  @lazySingleton
  AppDatabase get appDatabase => AppDatabase();

  @lazySingleton
  TaskDao get taskDao => TaskDao(appDatabase);

  @lazySingleton
  PomodoroDao get pomodoroDao => PomodoroDao(appDatabase);

  @lazySingleton
  ChatApiService chatApiService(SharedPreferences prefs) => ChatApiService(
        dio: dio,
        secureStorage: secureStorage,
        prefs: prefs,
      );

  @lazySingleton
  WhisperService whisperService() => WhisperService(
        dio: dio,
        secureStorage: secureStorage,
      );
}

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focusflow/core/database/app_database.dart';
import 'package:focusflow/features/agent_chat/data/datasources/agent_memory.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_local_datasource.dart';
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
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage(
        // The data protection keychain needs a signing entitlement that
        // unsigned local macOS builds do not have.
        mOptions: MacOsOptions(usesDataProtectionKeychain: false),
      );

  @lazySingleton
  AppDatabase get appDatabase => AppDatabase();

  @lazySingleton
  TaskDao taskDao(AppDatabase db) => TaskDao(db);

  @lazySingleton
  PomodoroDao pomodoroDao(AppDatabase db) => PomodoroDao(db);

  @lazySingleton
  ChatDao chatDao(AppDatabase db) => ChatDao(db);

  @lazySingleton
  AgentMemory agentMemory(SharedPreferences prefs) => AgentMemory(prefs);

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

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/features/agent_chat/data/datasources/whisper_service.dart';

class MockDio extends Mock implements Dio {}

class MockSecureStorage extends Mock implements FlutterSecureStorage {}

class FakeRequestOptions extends Fake implements RequestOptions {}

/// Returns a fake [MultipartFile] without touching the filesystem.
Future<MultipartFile> _fakeFileBuilder(String filePath) async =>
    MultipartFile.fromBytes([], filename: 'audio.m4a');

void main() {
  late MockDio mockDio;
  late MockSecureStorage mockStorage;
  late WhisperService service;

  setUpAll(() {
    registerFallbackValue(FakeRequestOptions());
  });

  setUp(() {
    mockDio = MockDio();
    mockStorage = MockSecureStorage();
    service = WhisperService(
      dio: mockDio,
      secureStorage: mockStorage,
      multipartFileBuilder: _fakeFileBuilder,
    );
  });

  group('WhisperService.transcribe', () {
    test('throws WhisperTranscriptionFailure when no API key', () async {
      when(() => mockStorage.read(key: 'openai_api_key'))
          .thenAnswer((_) async => null);

      expect(
        () => service.transcribe('/tmp/test.m4a'),
        throwsA(isA<WhisperTranscriptionFailure>()),
      );
    });

    test('sends multipart POST and returns transcribed text', () async {
      when(() => mockStorage.read(key: 'openai_api_key'))
          .thenAnswer((_) async => 'sk-test-key');

      when(() => mockDio.post<Map<String, dynamic>>(
            any(),
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            data: {'text': 'Hello world'},
            statusCode: 200,
            requestOptions: RequestOptions(),
          ));

      final result = await service.transcribe('/tmp/test.m4a', language: 'en');

      expect(result, 'Hello world');

      final captured = verify(() => mockDio.post<Map<String, dynamic>>(
            captureAny(),
            data: captureAny(named: 'data'),
            options: captureAny(named: 'options'),
          )).captured;

      expect(captured[0], 'https://api.openai.com/v1/audio/transcriptions');
    });

    test('throws WhisperTranscriptionFailure on empty response', () async {
      when(() => mockStorage.read(key: 'openai_api_key'))
          .thenAnswer((_) async => 'sk-test-key');

      when(() => mockDio.post<Map<String, dynamic>>(
            any(),
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            data: {'text': ''},
            statusCode: 200,
            requestOptions: RequestOptions(),
          ));

      expect(
        () => service.transcribe('/tmp/test.m4a'),
        throwsA(isA<WhisperTranscriptionFailure>()),
      );
    });

    test('throws WhisperTranscriptionFailure on DioException', () async {
      when(() => mockStorage.read(key: 'openai_api_key'))
          .thenAnswer((_) async => 'sk-test-key');

      when(() => mockDio.post<Map<String, dynamic>>(
            any(),
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenThrow(DioException(
            requestOptions: RequestOptions(),
            type: DioExceptionType.connectionTimeout,
          ));

      expect(
        () => service.transcribe('/tmp/test.m4a'),
        throwsA(isA<WhisperTranscriptionFailure>()),
      );
    });
  });
}

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:focusflow/core/error/failures.dart';

/// Builds a [MultipartFile] from a file path.
typedef MultipartFileBuilder = Future<MultipartFile> Function(String filePath);

Future<MultipartFile> _defaultMultipartFileBuilder(String filePath) {
  final ext = filePath.split('.').last;
  return MultipartFile.fromFile(filePath, filename: 'audio.$ext');
}

/// Transcribes audio files using Groq's free Whisper API.
///
/// Groq provides free access to the Whisper speech-to-text model.
/// Get a free API key at https://console.groq.com/keys
class WhisperService {
  WhisperService({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
    MultipartFileBuilder? multipartFileBuilder,
  })  : _dio = dio,
        _secureStorage = secureStorage,
        _multipartFileBuilder =
            multipartFileBuilder ?? _defaultMultipartFileBuilder;

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;
  final MultipartFileBuilder _multipartFileBuilder;

  static const _endpoint =
      'https://api.groq.com/openai/v1/audio/transcriptions';
  static const _apiKeyStorageKey = 'groq_api_key';

  /// Transcribe an audio file at [filePath] to text.
  ///
  /// Optionally pass [language] as an ISO-639-1 code (e.g. 'en', 'lt')
  /// to hint Whisper for better accuracy.
  ///
  /// Throws [WhisperTranscriptionFailure] on any error.
  Future<String> transcribe(String filePath, {String? language}) async {
    final apiKey = await _secureStorage.read(key: _apiKeyStorageKey);
    if (apiKey == null || apiKey.isEmpty) {
      throw const Failure.whisperTranscription(
        message:
            'Add your free Groq API key in Chat Settings to use voice input. '
            'Get one at console.groq.com/keys',
      );
    }

    try {
      final multipartFile = await _multipartFileBuilder(filePath);

      final formData = FormData.fromMap({
        'file': multipartFile,
        'model': 'whisper-large-v3-turbo',
        if (language != null) 'language': language,
      });

      final response = await _dio.post<Map<String, dynamic>>(
        _endpoint,
        data: formData,
        options: Options(
          headers: {'Authorization': 'Bearer $apiKey'},
          contentType: 'multipart/form-data',
        ),
      );

      final text = (response.data?['text'] as String?)?.trim() ?? '';
      if (text.isEmpty) {
        throw const Failure.whisperTranscription(
          message: 'No speech detected. Try again.',
        );
      }

      return text;
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw Failure.whisperTranscription(
        message: e.response?.statusCode == 401
            ? 'Invalid Groq API key. Check Chat Settings.'
            : 'Transcription failed. Check your connection.',
      );
    } catch (e) {
      throw Failure.whisperTranscription(
        message: 'Transcription failed: ${e.toString()}',
      );
    }
  }
}

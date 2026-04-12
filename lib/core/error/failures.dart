import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

@freezed
sealed class Failure with _$Failure {
  const factory Failure.server({
    required String message,
    int? statusCode,
  }) = ServerFailure;

  const factory Failure.database({
    required String message,
  }) = DatabaseFailure;

  const factory Failure.network({
    String? message,
  }) = NetworkFailure;

  const factory Failure.cache({
    required String message,
  }) = CacheFailure;

  const factory Failure.validation({
    required String message,
    Map<String, String>? fieldErrors,
  }) = ValidationFailure;

  const factory Failure.notFound({
    required String entity,
    String? id,
  }) = NotFoundFailure;

  const factory Failure.unauthorized({
    String? message,
  }) = UnauthorizedFailure;

  const factory Failure.whisperTranscription({
    required String message,
  }) = WhisperTranscriptionFailure;

  const factory Failure.unexpected({
    required String message,
    Object? error,
    StackTrace? stackTrace,
  }) = UnexpectedFailure;
}

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import 'llm_provider.dart';

import 'package:focusflow/core/l10n/l10n.dart';

/// POSTs [body] and yields the response line by line.
///
/// Decoding is done on the byte stream so multi-byte characters split across
/// network chunks survive intact.
Stream<String> postLines(
  Dio dio,
  String url, {
  required Map<String, String> headers,
  required Map<String, dynamic> body,
}) async* {
  final Response<ResponseBody> response;
  try {
    response = await dio.post<ResponseBody>(
      url,
      data: jsonEncode(body),
      options: Options(
        headers: {...headers, 'content-type': 'application/json'},
        responseType: ResponseType.stream,
        validateStatus: (_) => true,
      ),
    );
  } on DioException catch (e) {
    throw LlmException(_connectionMessage(e));
  }

  final lines = response.data!.stream
      .cast<List<int>>()
      .transform(utf8.decoder)
      .transform(const LineSplitter());

  final status = response.statusCode ?? 0;
  if (status >= 400) {
    final text = (await lines.toList()).join('\n');
    throw LlmException(_apiMessage(status, text), statusCode: status);
  }

  try {
    yield* lines;
  } on DioException catch (e) {
    throw LlmException(_connectionMessage(e));
  }
}

/// Decodes the JSON payload of each `data:` line of a server-sent event stream.
Stream<Map<String, dynamic>> sseEvents(Stream<String> lines) async* {
  await for (final line in lines) {
    if (!line.startsWith('data:')) continue;
    final data = line.substring(5).trim();
    if (data.isEmpty || data == '[DONE]') continue;
    try {
      final decoded = jsonDecode(data);
      if (decoded is Map<String, dynamic>) yield decoded;
    } on FormatException {
      continue;
    }
  }
}

/// GETs a JSON object, mapping failures to [LlmException].
Future<Map<String, dynamic>> getJson(
  Dio dio,
  String url, {
  Map<String, String> headers = const {},
}) async {
  try {
    final response = await dio.get<dynamic>(
      url,
      options: Options(headers: headers, validateStatus: (_) => true),
    );
    final status = response.statusCode ?? 0;
    if (status >= 400) {
      throw LlmException(
        _apiMessage(status, jsonEncode(response.data)),
        statusCode: status,
      );
    }
    final data = response.data;
    return (data is String ? jsonDecode(data) : data) as Map<String, dynamic>;
  } on DioException catch (e) {
    throw LlmException(_connectionMessage(e));
  }
}

/// Parses tool arguments, which some APIs send as a JSON string.
Map<String, dynamic> decodeArguments(Object? raw) {
  if (raw is Map) return Map<String, dynamic>.from(raw);
  if (raw is! String || raw.trim().isEmpty) return {};
  try {
    final decoded = jsonDecode(raw);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : {};
  } on FormatException {
    return {};
  }
}

String _connectionMessage(DioException e) => switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        currentL10n.errTimeout,
      DioExceptionType.connectionError => offersOllama
          ? currentL10n.errUnreachable
          : currentL10n.errUnreachablePhone,
      _ => currentL10n.errNetwork(e.message ?? e.type.name),
    };

String _apiMessage(int status, String body) {
  var detail = body;
  try {
    var decoded = jsonDecode(body);
    if (decoded is List && decoded.isNotEmpty) decoded = decoded.first;
    if (decoded is Map) {
      final error = decoded['error'];
      detail = switch (error) {
        {'message': final String message} => message,
        final String message => message,
        _ => (decoded['message'] as String?) ?? body,
      };
    }
  } on FormatException {
    // Keep the raw body.
  }
  return switch (status) {
    401 || 403 => currentL10n.errKeyRejected(detail, status),
    404 => currentL10n.errModelNotFound(detail),
    429 => currentL10n.errRateLimit(detail),
    _ => '$status: $detail',
  };
}

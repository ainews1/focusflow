import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Answers every request with the next queued body and records what was sent.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.bodies, {this.status = 200});

  final List<String> bodies;
  final int status;
  final requests = <Map<String, dynamic>>[];
  final uris = <Uri>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    uris.add(options.uri);
    final data = options.data;
    if (data is String) {
      requests.add(jsonDecode(data) as Map<String, dynamic>);
    }
    final bytes = utf8.encode(bodies.removeAt(0));
    return ResponseBody(
      // Three-byte chunks split lines and multi-byte characters.
      Stream.fromIterable([
        for (var i = 0; i < bytes.length; i += 3)
          Uint8List.fromList(
            bytes.sublist(i, i + 3 > bytes.length ? bytes.length : i + 3),
          ),
      ]),
      status,
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio fakeDio(FakeAdapter adapter) => Dio()..httpClientAdapter = adapter;

String sse(List<Map<String, dynamic>> events) =>
    events.map((e) => 'data: ${jsonEncode(e)}\n\n').join();

import 'dart:convert';

import 'package:drift/drift.dart';

// ---------------------------------------------------------------------------
// DateTimeConverter (nullable)
// ---------------------------------------------------------------------------

/// Converts a nullable [DateTime] to/from an ISO 8601 [String] for Drift
/// text columns.
class DateTimeConverter extends TypeConverter<DateTime?, String?> {
  const DateTimeConverter();

  @override
  DateTime? fromSql(String? fromDb) =>
      fromDb != null ? DateTime.parse(fromDb) : null;

  @override
  String? toSql(DateTime? value) => value?.toIso8601String();
}

// ---------------------------------------------------------------------------
// DurationConverter
// ---------------------------------------------------------------------------

/// Converts a [Duration] to/from an [int] representing total seconds for
/// Drift integer columns.
class DurationConverter extends TypeConverter<Duration, int> {
  const DurationConverter();

  @override
  Duration fromSql(int fromDb) => Duration(seconds: fromDb);

  @override
  int toSql(Duration value) => value.inSeconds;
}

// ---------------------------------------------------------------------------
// JsonMapConverter
// ---------------------------------------------------------------------------

/// Converts a [Map<String, dynamic>] to/from a JSON-encoded [String] for
/// Drift text columns.
class JsonMapConverter extends TypeConverter<Map<String, dynamic>, String> {
  const JsonMapConverter();

  @override
  Map<String, dynamic> fromSql(String fromDb) =>
      jsonDecode(fromDb) as Map<String, dynamic>;

  @override
  String toSql(Map<String, dynamic> value) => jsonEncode(value);
}

// ---------------------------------------------------------------------------
// StringListConverter
// ---------------------------------------------------------------------------

/// Converts a [List<String>] to/from a JSON-encoded [String] for Drift text
/// columns.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

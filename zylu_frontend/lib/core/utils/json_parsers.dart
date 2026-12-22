import 'dart:convert';

import 'date_formatter.dart';

/// Strict, null-safe, whitespace-trimmed JSON parsing and encoding helpers.
///
/// Ensures malformed types or extra whitespace never crash `fromJson()` or
/// leak dirty strings into API payloads / SQLite rows.
class JsonParsers {
  JsonParsers._();

  static String readString(
    Map<String, dynamic> json,
    String key, {
    String fallback = '',
  }) {
    final value = json[key];
    if (value == null) return fallback;
    return value.toString().trim();
  }

  static String? readOptionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    final trimmed = value.toString().trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static int readInt(
    Map<String, dynamic> json,
    String key, {
    int fallback = 0,
  }) {
    final value = json[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? fallback;
    return fallback;
  }

  static bool? readOptionalBool(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      if (lower == 'true' || lower == '1') return true;
      if (lower == 'false' || lower == '0') return false;
    }
    return null;
  }

  static DateTime? readOptionalDateOnly(Map<String, dynamic> json, String key) {
    final raw = readOptionalString(json, key);
    if (raw == null) return null;
    try {
      return DateFormatter.parseDateOnly(raw);
    } on FormatException {
      return null;
    }
  }

  static DateTime? readOptionalDateTime(
    Map<String, dynamic> json,
    String key,
  ) => DateFormatter.tryParseDateTime(json[key]);

  static Map<String, dynamic> readMap(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((k, v) => MapEntry<String, dynamic>(k.toString(), v));
    }
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) return decoded;
      } on FormatException {
        return const <String, dynamic>{};
      }
    }
    return const <String, dynamic>{};
  }

  static List<String> readStringList(Object? raw) {
    if (raw is! List) return <String>[];
    return raw
        .map((e) => e?.toString().trim() ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
  }

  static Map<String, String> readStringMap(Object? raw) {
    final map = readMap(raw);
    final result = <String, String>{};
    map.forEach((k, v) {
      if (v != null) {
        final trimmed = v.toString().trim();
        if (trimmed.isNotEmpty) result[k.trim()] = trimmed;
      }
    });
    return result;
  }

  static String? encodeOptionalMap(Map<String, String> map) =>
      map.isEmpty ? null : jsonEncode(map);
}

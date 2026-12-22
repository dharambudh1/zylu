import 'package:intl/intl.dart';

/// Shared date formatting and ISO parsing helpers.
class DateFormatter {
  DateFormatter._();

  static final DateFormat _apiDate = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayDate = DateFormat('dd MMM yyyy');
  static final DateFormat _displayDateTime = DateFormat('dd MMM yyyy, hh:mm a');

  static String toApiDate(DateTime date) => _apiDate.format(date.toUtc());

  static String toDisplayDate(DateTime? date) =>
      date == null ? '—' : _displayDate.format(date.toLocal());

  static String toDisplayDateTime(DateTime? date) =>
      date == null ? '—' : _displayDateTime.format(date.toLocal());

  static DateTime parseDateOnly(String raw) {
    final trimmed = raw.trim();
    final datePart = trimmed.length >= 10 ? trimmed.substring(0, 10) : trimmed;
    final parsed = DateTime.parse('${datePart}T00:00:00Z');
    return DateTime.utc(parsed.year, parsed.month, parsed.day);
  }

  static DateTime? tryParseDateTime(Object? raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw.toUtc();
    if (raw is String && raw.trim().isNotEmpty) {
      return DateTime.tryParse(raw.trim())?.toUtc();
    }
    return null;
  }

  static String formatExperienceMonths(int totalMonths) {
    final years = totalMonths ~/ 12;
    final months = totalMonths % 12;
    if (years == 0) return '${months}m';
    if (months == 0) return '${years}y';
    return '${years}y ${months}m';
  }
}

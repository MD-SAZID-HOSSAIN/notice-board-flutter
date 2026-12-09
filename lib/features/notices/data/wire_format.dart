/// Text formats the mock API and the repository agree on.
///
/// Dates and times are the server's local time, with no zone or offset.
library;

/// A time of day read from `HH:mm:ss`.
typedef ClockTime = ({int hour, int minute, int second});

String _two(int value) => value.toString().padLeft(2, '0');

/// `yyyy-MM-dd`.
String formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${_two(date.month)}-${_two(date.day)}';

/// `yyyy-MM-ddTHH:mm:ss`, to the second, with no offset.
String formatServerTime(DateTime time) =>
    '${formatDate(time)}T${_two(time.hour)}:${_two(time.minute)}:${_two(time.second)}';

final RegExp _clockPattern = RegExp(r'^(\d{2}):(\d{2}):(\d{2})$');
final RegExp _datePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
final RegExp _serverTimePattern = RegExp(
  r'^(\d{4}-\d{2}-\d{2})T(\d{2}:\d{2}:\d{2})$',
);

/// Reads `HH:mm:ss`. Throws [FormatException] for anything else.
ClockTime parseClockTime(String text) {
  final match = _clockPattern.firstMatch(text);
  if (match == null) {
    throw FormatException('Expected a time like 09:45:00', text);
  }
  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  final second = int.parse(match.group(3)!);
  if (hour > 23 || minute > 59 || second > 59) {
    throw FormatException('Time out of range', text);
  }
  return (hour: hour, minute: minute, second: second);
}

/// Reads `yyyy-MM-dd` as local midnight. Throws [FormatException] for anything
/// else, including dates that do not exist such as 2026-02-30.
DateTime parseDate(String text) {
  final match = _datePattern.firstMatch(text);
  if (match == null) {
    throw FormatException('Expected a date like 2026-12-09', text);
  }
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    throw FormatException('Date does not exist', text);
  }
  return date;
}

/// Reads `yyyy-MM-ddTHH:mm:ss` (what [formatServerTime] writes).
DateTime parseServerTime(String text) {
  final match = _serverTimePattern.firstMatch(text);
  if (match == null) {
    throw FormatException('Expected a time like 2026-12-09T20:30:00', text);
  }
  final date = parseDate(match.group(1)!);
  final time = parseClockTime(match.group(2)!);
  return DateTime(
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
    time.second,
  );
}

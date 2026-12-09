import 'package:notice_board/features/notices/data/wire_format.dart';

/// The mock's fixed date rule (D-06).
///
/// The seed has only a time of day. The record at 0-based file [position] is
/// dated `position ~/ 2` days before the date of [serverTime]. If that moment
/// would be later than [serverTime], it moves back one more day, so nothing is
/// ever published in the future.
DateTime publishedAtFor({
  required int position,
  required String time,
  required DateTime serverTime,
}) {
  final clock = parseClockTime(time);

  DateTime daysBack(int days) => DateTime(
    serverTime.year,
    serverTime.month,
    serverTime.day - days,
    clock.hour,
    clock.minute,
    clock.second,
  );

  final published = daysBack(position ~/ 2);
  return published.isAfter(serverTime)
      ? daysBack(position ~/ 2 + 1)
      : published;
}

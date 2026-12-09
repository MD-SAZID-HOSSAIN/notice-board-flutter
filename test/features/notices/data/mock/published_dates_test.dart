import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/mock/published_dates.dart';

void main() {
  // Wednesday 9 Dec 2026, 20:30.
  final serverTime = DateTime(2026, 12, 9, 20, 30);

  group('publishedAtFor: the position decides how many days back', () {
    test('positions 0 and 1 are today', () {
      expect(
        publishedAtFor(position: 0, time: '09:45:00', serverTime: serverTime),
        DateTime(2026, 12, 9, 9, 45),
      );
      expect(
        publishedAtFor(position: 1, time: '11:59:59', serverTime: serverTime),
        DateTime(2026, 12, 9, 11, 59, 59),
      );
    });

    test('positions 2 and 3 are one day back', () {
      expect(
        publishedAtFor(position: 2, time: '16:00:01', serverTime: serverTime),
        DateTime(2026, 12, 8, 16, 0, 1),
      );
      expect(
        publishedAtFor(position: 3, time: '17:30:00', serverTime: serverTime),
        DateTime(2026, 12, 8, 17, 30),
      );
    });

    test('position 11 (the 12th notice) is five days back', () {
      expect(
        publishedAtFor(position: 11, time: '18:10:00', serverTime: serverTime),
        DateTime(2026, 12, 4, 18, 10),
      );
    });

    test('crosses a month boundary correctly', () {
      final march = DateTime(2026, 3, 1, 12);
      expect(
        publishedAtFor(position: 2, time: '08:00:00', serverTime: march),
        DateTime(2026, 2, 28, 8),
      );
      expect(
        publishedAtFor(position: 4, time: '08:00:00', serverTime: march),
        DateTime(2026, 2, 27, 8),
      );
    });
  });

  group('publishedAtFor: nothing is later than server_time', () {
    test('a time later than the server clock moves back one more day', () {
      final morning = DateTime(2026, 12, 9, 8);
      expect(
        publishedAtFor(position: 0, time: '09:45:00', serverTime: morning),
        DateTime(2026, 12, 8, 9, 45),
      );
    });

    test('a record already dated yesterday is never moved', () {
      final morning = DateTime(2026, 12, 9, 8);
      expect(
        publishedAtFor(position: 2, time: '23:59:59', serverTime: morning),
        DateTime(2026, 12, 8, 23, 59, 59),
      );
    });

    test('exactly server_time is allowed and does not move', () {
      final now = DateTime(2026, 12, 9, 9, 45);
      expect(
        publishedAtFor(position: 0, time: '09:45:00', serverTime: now),
        now,
      );
    });

    test('one second later than server_time moves back', () {
      final now = DateTime(2026, 12, 9, 9, 45);
      expect(
        publishedAtFor(position: 0, time: '09:45:01', serverTime: now),
        DateTime(2026, 12, 8, 9, 45, 1),
      );
    });

    test('holds for every position at every hour of the day', () {
      for (var hour = 0; hour < 24; hour++) {
        final now = DateTime(2026, 12, 9, hour, 17, 3);
        for (var position = 0; position < 12; position++) {
          for (final time in <String>['00:00:00', '09:45:00', '23:59:59']) {
            final published = publishedAtFor(
              position: position,
              time: time,
              serverTime: now,
            );
            expect(
              published.isAfter(now),
              isFalse,
              reason: 'position $position at $time with server_time $now',
            );
          }
        }
      }
    });
  });

  test('an invalid time is a FormatException', () {
    expect(
      () =>
          publishedAtFor(position: 0, time: '25:00:00', serverTime: serverTime),
      throwsFormatException,
    );
  });
}

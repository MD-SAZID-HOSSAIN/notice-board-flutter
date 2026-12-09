import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/wire_format.dart';

void main() {
  group('formatDate', () {
    test('pads month and day', () {
      expect(formatDate(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('ignores the time of day', () {
      expect(formatDate(DateTime(2026, 12, 9, 23, 59, 59)), '2026-12-09');
    });
  });

  group('formatServerTime', () {
    test('is local time to the second, with no offset', () {
      expect(
        formatServerTime(DateTime(2026, 12, 9, 20, 30, 5, 123, 456)),
        '2026-12-09T20:30:05',
      );
    });

    test('pads every part', () {
      expect(
        formatServerTime(DateTime(2026, 1, 2, 3, 4, 5)),
        '2026-01-02T03:04:05',
      );
    });
  });

  group('parseClockTime', () {
    test('reads HH:mm:ss', () {
      expect(parseClockTime('09:45:00'), (hour: 9, minute: 45, second: 0));
      expect(parseClockTime('23:59:59'), (hour: 23, minute: 59, second: 59));
      expect(parseClockTime('00:00:00'), (hour: 0, minute: 0, second: 0));
    });

    for (final bad in <String>[
      '',
      '9:45:00',
      '09:45',
      '24:00:00',
      '12:60:00',
      '12:00:60',
      'ab:cd:ef',
      '09:45:00 ',
      '09-45-00',
    ]) {
      test('rejects "$bad"', () {
        expect(() => parseClockTime(bad), throwsFormatException);
      });
    }
  });

  group('parseDate', () {
    test('reads yyyy-MM-dd as local midnight', () {
      expect(parseDate('2026-12-09'), DateTime(2026, 12, 9));
    });

    for (final bad in <String>[
      '',
      '26-12-09',
      '2026-13-01',
      '2026-02-30',
      '2026-12-9',
      'today',
    ]) {
      test('rejects "$bad"', () {
        expect(() => parseDate(bad), throwsFormatException);
      });
    }
  });

  group('parseServerTime', () {
    test('round-trips what formatServerTime writes', () {
      final time = DateTime(2026, 12, 9, 20, 30, 5);
      expect(parseServerTime(formatServerTime(time)), time);
    });

    for (final bad in <String>[
      '',
      '2026-12-09',
      '2026-12-09 20:30:05',
      '2026-12-09T20:30',
      '2026-12-09T20:30:05Z',
    ]) {
      test('rejects "$bad"', () {
        expect(() => parseServerTime(bad), throwsFormatException);
      });
    }
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notice_ordering.dart';

Notice _notice(String id, DateTime publishedAt) => Notice(
  id: id,
  category: NoticeCategory.general,
  title: const LocalizedText(en: 'T', bn: 'T'),
  body: const LocalizedText(en: 'B', bn: 'B'),
  publishedAt: publishedAt,
  isRead: false,
);

void main() {
  test('newest first', () {
    final sorted = <Notice>[
      _notice('a', DateTime(2026, 12, 7, 10)),
      _notice('b', DateTime(2026, 12, 9, 9)),
      _notice('c', DateTime(2026, 12, 8, 23)),
    ].newestFirst();

    expect(sorted.map((n) => n.id), <String>['b', 'c', 'a']);
  });

  test('the time of day decides within one date', () {
    final sorted = <Notice>[
      _notice('morning', DateTime(2026, 12, 9, 9)),
      _notice('evening', DateTime(2026, 12, 9, 19)),
    ].newestFirst();

    expect(sorted.map((n) => n.id), <String>['evening', 'morning']);
  });

  test('a tie goes to the larger id first', () {
    final at = DateTime(2026, 12, 9, 9);
    final sorted = <Notice>[
      _notice('n_001', at),
      _notice('n_003', at),
      _notice('n_002', at),
    ].newestFirst();

    expect(sorted.map((n) => n.id), <String>['n_003', 'n_002', 'n_001']);
  });

  test('returns a new list and leaves the input alone', () {
    final input = <Notice>[
      _notice('a', DateTime(2026, 12, 7)),
      _notice('b', DateTime(2026, 12, 9)),
    ];

    final sorted = input.newestFirst();

    expect(input.map((n) => n.id), <String>['a', 'b']);
    expect(sorted, isNot(same(input)));
  });

  test('an empty list stays empty', () {
    expect(<Notice>[].newestFirst(), isEmpty);
  });
}

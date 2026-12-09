import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notice_filter.dart';

import '../../../helpers/notice_fixtures.dart';

void main() {
  final notices = [
    makeNotice('a'),
    makeNotice('b', isRead: true),
    makeNotice('c'),
    makeNotice('d', isRead: true),
  ];

  group('NoticeFilter.all', () {
    test('keeps every notice in order', () {
      expect(NoticeFilter.all.apply(notices).map((n) => n.id), [
        'a',
        'b',
        'c',
        'd',
      ]);
    });
  });

  group('NoticeFilter.unread', () {
    test('keeps only unread notices, in order', () {
      expect(NoticeFilter.unread.apply(notices).map((n) => n.id), ['a', 'c']);
    });

    test('keeps the open notice even when it is read', () {
      expect(NoticeFilter.unread.apply(notices, openId: 'b').map((n) => n.id), [
        'a',
        'b',
        'c',
      ]);
    });

    test('an open notice that is not in the list adds nothing', () {
      expect(
        NoticeFilter.unread.apply(notices, openId: 'zzz').map((n) => n.id),
        ['a', 'c'],
      );
    });

    test('is empty when everything is read', () {
      final allRead = [makeNotice('a', isRead: true)];
      expect(NoticeFilter.unread.apply(allRead), isEmpty);
    });
  });

  group('the category filters', () {
    final mixed = [
      makeNotice('e1', category: NoticeCategory.exams),
      makeNotice('e2', category: NoticeCategory.exams, isRead: true),
      makeNotice('k1', category: NoticeCategory.classes),
      makeNotice('k2', category: NoticeCategory.classes, isRead: true),
      makeNotice('g1'),
      makeNotice('g2', isRead: true),
    ];

    test('Exams keeps the exam notices, read and unread', () {
      expect(NoticeFilter.exams.apply(mixed).map((n) => n.id), ['e1', 'e2']);
    });

    test('Classes keeps the class notices, read and unread', () {
      expect(NoticeFilter.classes.apply(mixed).map((n) => n.id), ['k1', 'k2']);
    });

    test('general notices show under All and Unread only', () {
      expect(NoticeFilter.all.apply(mixed).map((n) => n.id), contains('g2'));
      expect(NoticeFilter.unread.apply(mixed).map((n) => n.id), contains('g1'));
      for (final filter in [NoticeFilter.exams, NoticeFilter.classes]) {
        final ids = filter.apply(mixed).map((n) => n.id);
        expect(ids, isNot(contains('g1')));
        expect(ids, isNot(contains('g2')));
      }
    });

    test('keeps the order it was given', () {
      final reversed = mixed.reversed.toList();
      expect(NoticeFilter.exams.apply(reversed).map((n) => n.id), ['e2', 'e1']);
    });

    test('a category with no notices gives an empty list', () {
      final onlyExams = [makeNotice('e1', category: NoticeCategory.exams)];
      expect(NoticeFilter.classes.apply(onlyExams), isEmpty);
    });

    test(
      'the open notice is not added to a category it does not belong to',
      () {
        expect(NoticeFilter.exams.apply(mixed, openId: 'k1').map((n) => n.id), [
          'e1',
          'e2',
        ]);
      },
    );

    test('there is one filter per chip, in the wireframe order', () {
      expect(NoticeFilter.values, [
        NoticeFilter.all,
        NoticeFilter.unread,
        NoticeFilter.exams,
        NoticeFilter.classes,
      ]);
    });

    test(
      'the unread count ignores the filter: it counts every unread notice',
      () {
        expect(unreadCount(mixed), 3);
        expect(
          unreadCount(NoticeFilter.exams.apply(mixed)),
          1,
          reason: 'filtering first would give a different, wrong, badge',
        );
      },
    );
  });

  test('unreadCount counts the unread notices', () {
    expect(unreadCount(notices), 2);
    expect(unreadCount(const []), 0);
  });
}

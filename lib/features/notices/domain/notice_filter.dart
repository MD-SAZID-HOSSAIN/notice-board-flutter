import 'package:notice_board/features/notices/domain/notice.dart';

/// Which notices the list shows. One is selected at a time, as in the
/// wireframe: All, Unread, Exams, Classes (D-24). So there is no "unread
/// exams". General notices show under All and Unread only.
enum NoticeFilter {
  all,
  unread,
  exams,
  classes;

  /// The notices this filter keeps, in the order given.
  ///
  /// [openId] is the notice the user has open. It stays in the list even when
  /// the filter would drop it, so a card does not vanish under the user's
  /// finger the moment it turns read: it leaves when it is closed (or the
  /// filter changes) and the list is built again without it.
  List<Notice> apply(List<Notice> notices, {String? openId}) {
    return switch (this) {
      NoticeFilter.all => notices,
      NoticeFilter.unread => <Notice>[
        for (final notice in notices)
          if (!notice.isRead || notice.id == openId) notice,
      ],
      NoticeFilter.exams => _inCategory(notices, NoticeCategory.exams),
      NoticeFilter.classes => _inCategory(notices, NoticeCategory.classes),
    };
  }

  /// Every notice of [category], read or not: a read exam notice stays under
  /// Exams, because the chip is about the subject, not about what is unread.
  static List<Notice> _inCategory(
    List<Notice> notices,
    NoticeCategory category,
  ) {
    return <Notice>[
      for (final notice in notices)
        if (notice.category == category) notice,
    ];
  }
}

/// How many of [notices] are unread. The badge on the Unread chip shows it.
int unreadCount(Iterable<Notice> notices) =>
    notices.where((notice) => !notice.isRead).length;

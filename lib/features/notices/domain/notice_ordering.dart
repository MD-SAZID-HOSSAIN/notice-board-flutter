import 'package:notice_board/features/notices/domain/notice.dart';

extension NoticeOrdering on Iterable<Notice> {
  /// A new list, newest first (X3). A tie goes to the larger id first.
  List<Notice> newestFirst() {
    final sorted = toList();
    sorted.sort((a, b) {
      final byTime = b.publishedAt.compareTo(a.publishedAt);
      return byTime != 0 ? byTime : b.id.compareTo(a.id);
    });
    return sorted;
  }
}

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_board/features/notices/domain/notice.dart';

part 'notices_snapshot.freezed.dart';

/// The answer to one fetch: the notices as the server saw them at [serverTime].
@freezed
abstract class NoticesSnapshot with _$NoticesSnapshot {
  const factory NoticesSnapshot({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticesSnapshot;
}

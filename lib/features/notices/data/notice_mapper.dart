import 'package:notice_board/features/notices/data/dto/notice_dto.dart';
import 'package:notice_board/features/notices/data/wire_format.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notices_snapshot.dart';

extension NoticeDtoMapper on NoticeDto {
  /// Throws [FormatException] if `published_at` or `published_date` is invalid.
  ///
  /// A record without `published_date` is dated [fallbackDate].
  Notice toDomain({required DateTime fallbackDate}) {
    final date = publishedDate == null
        ? fallbackDate
        : parseDate(publishedDate!);
    final time = parseClockTime(publishedAt);
    return Notice(
      id: id,
      // An unknown category must not break the whole list.
      category:
          NoticeCategory.values.asNameMap()[category] ?? NoticeCategory.general,
      title: LocalizedText(en: titleEn, bn: titleBn),
      body: LocalizedText(en: bodyEn, bn: bodyBn),
      publishedAt: DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
        time.second,
      ),
      isRead: isRead,
    );
  }
}

extension NoticesResponseDtoMapper on NoticesResponseDto {
  /// Throws [FormatException] if `server_time` or any record is invalid.
  NoticesSnapshot toSnapshot() {
    final time = parseServerTime(serverTime);
    final today = DateTime(time.year, time.month, time.day);
    return NoticesSnapshot(
      serverTime: time,
      notices: <Notice>[
        for (final dto in notices) dto.toDomain(fallbackDate: today),
      ],
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/l10n/locale_keys.g.dart';

/// "Today, 14:05", "Yesterday, 09:30" or "Dec 9, 14:05" (D-50).
///
/// Time is 24-hour in both languages. `intl` writes Bangla digits for `bn`, so
/// the same call gives "আজ, ১৪:০৫". "Today" is the day of [serverTime], the
/// same clock the mock used to date the notices.
String noticeWhen(
  DateTime publishedAt,
  DateTime serverTime,
  String languageCode,
) {
  final time = DateFormat.Hm(languageCode).format(publishedAt);
  final today = DateUtils.dateOnly(serverTime);
  final day = DateUtils.dateOnly(publishedAt);
  final daysAgo = today.difference(day).inDays;

  if (daysAgo == 0) {
    return LocaleKeys.notice_when_today.tr(namedArgs: {'time': time});
  }
  if (daysAgo == 1) {
    return LocaleKeys.notice_when_yesterday.tr(namedArgs: {'time': time});
  }
  return LocaleKeys.notice_when_date.tr(
    namedArgs: {
      'date': DateFormat.MMMd(languageCode).format(publishedAt),
      'time': time,
    },
  );
}

/// The card subtitle: "Today, 14:05 · Exams".
String noticeSubtitle(Notice notice, DateTime serverTime, String languageCode) {
  return LocaleKeys.notice_subtitle.tr(
    namedArgs: {
      'when': noticeWhen(notice.publishedAt, serverTime, languageCode),
      'category': categoryLabel(notice.category),
    },
  );
}

/// The category name in the current language.
String categoryLabel(NoticeCategory category) => switch (category) {
  NoticeCategory.exams => LocaleKeys.category_exams.tr(),
  NoticeCategory.classes => LocaleKeys.category_classes.tr(),
  NoticeCategory.general => LocaleKeys.category_general.tr(),
};

/// The icon tile glyph for a category (D-22).
IconData categoryIcon(NoticeCategory category) => switch (category) {
  NoticeCategory.exams => Icons.campaign_outlined,
  NoticeCategory.classes => Icons.videocam_outlined,
  NoticeCategory.general => Icons.description_outlined,
};

/// [count] written with the digits of [languageCode] ("৬" in Bangla).
String localizedCount(int count, String languageCode) =>
    NumberFormat.decimalPattern(languageCode).format(count);

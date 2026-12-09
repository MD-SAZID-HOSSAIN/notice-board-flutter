import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

/// What a notice is about. The Exams and Classes chips (phase 5) filter on it.
enum NoticeCategory { exams, classes, general }

/// A text that exists in English and Bangla.
@freezed
abstract class LocalizedText with _$LocalizedText {
  const LocalizedText._();

  const factory LocalizedText({required String en, required String bn}) =
      _LocalizedText;

  /// The text for [languageCode] (`en` or `bn`).
  ///
  /// Anything else, and a blank Bangla text, gives the English text, so the
  /// screen never shows an empty title or body.
  String forLanguage(String languageCode) {
    if (languageCode == 'bn' && bn.trim().isNotEmpty) return bn;
    return en;
  }
}

/// One notice, as the screens use it.
@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required LocalizedText title,
    required LocalizedText body,

    /// Date and time in the server's local time (no zone).
    required DateTime publishedAt,
    required bool isRead,
  }) = _Notice;
}

// freezed reads @JsonSerializable from its factory constructors, which the
// analyzer flags even though it is the documented way to set field_rename.
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// One notice on the wire: snake_case keys, `published_at` as `HH:mm:ss`.
///
/// `published_date` (`yyyy-MM-dd`) is the one field the mock adds to the
/// brief's records (D-06). A server that omits it means "today".
@freezed
abstract class NoticeDto with _$NoticeDto {
  @JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
  const factory NoticeDto({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required String publishedAt,
    String? publishedDate,
    required bool isRead,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, Object?> json) =>
      _$NoticeDtoFromJson(json);
}

/// `GET /notices` and `GET /notices?filter=unread`: `{ server_time, notices }`.
@freezed
abstract class NoticesResponseDto with _$NoticesResponseDto {
  @JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
  const factory NoticesResponseDto({
    required String serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, Object?> json) =>
      _$NoticesResponseDtoFromJson(json);
}

/// `POST /notices/{id}/read`: `{ id, is_read: true }`.
@freezed
abstract class MarkReadResponseDto with _$MarkReadResponseDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MarkReadResponseDto({
    required String id,
    required bool isRead,
  }) = _MarkReadResponseDto;

  factory MarkReadResponseDto.fromJson(Map<String, Object?> json) =>
      _$MarkReadResponseDtoFromJson(json);
}

/// `POST /notices/read-all`: `{ updated: <count> }`.
@freezed
abstract class MarkAllReadResponseDto with _$MarkAllReadResponseDto {
  const factory MarkAllReadResponseDto({required int updated}) =
      _MarkAllReadResponseDto;

  factory MarkAllReadResponseDto.fromJson(Map<String, Object?> json) =>
      _$MarkAllReadResponseDtoFromJson(json);
}

import 'package:dio/dio.dart';
import 'package:notice_board/features/notices/data/dto/notice_dto.dart';
import 'package:notice_board/features/notices/data/notice_mapper.dart';
import 'package:notice_board/features/notices/domain/notice_ordering.dart';
import 'package:notice_board/features/notices/domain/notices_exception.dart';
import 'package:notice_board/features/notices/domain/notices_repository.dart';
import 'package:notice_board/features/notices/domain/notices_snapshot.dart';

/// The repository over a [Dio] client. In this app the client's "network" is
/// the mock API (`MockNoticesAdapter`); a real server would work unchanged.
class NoticesRepositoryImpl implements NoticesRepository {
  const NoticesRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<NoticesSnapshot> fetchNotices({bool unreadOnly = false}) =>
      _guard(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/notices',
          queryParameters: unreadOnly
              ? const <String, Object?>{'filter': 'unread'}
              : null,
        );
        final snapshot = NoticesResponseDto.fromJson(response.data!)
            .toSnapshot();
        // Order here, so the guarantee does not depend on the server.
        return snapshot.copyWith(notices: snapshot.notices.newestFirst());
      });

  @override
  Future<void> markRead(String id) => _guard(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/notices/${Uri.encodeComponent(id)}/read',
    );
    final answer = MarkReadResponseDto.fromJson(response.data!);
    if (answer.id != id || !answer.isRead) {
      throw const NoticesException(NoticesFailureKind.unexpected);
    }
  });

  @override
  Future<int> markAllRead() => _guard(() async {
    final response = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return MarkAllReadResponseDto.fromJson(response.data!).updated;
  });

  /// Turns every failure into a [NoticesException] so no Dio type, status code
  /// or raw message reaches a screen.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on NoticesException {
      rethrow;
    } on DioException catch (error) {
      throw NoticesException(_kindOf(error), cause: error);
    } catch (error) {
      // A payload the app cannot read (bad JSON shape, bad date) lands here.
      throw NoticesException(NoticesFailureKind.unexpected, cause: error);
    }
  }

  NoticesFailureKind _kindOf(DioException error) => switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => NoticesFailureKind.offline,
    DioExceptionType.badResponse => NoticesFailureKind.server,
    DioExceptionType.badCertificate ||
    DioExceptionType.transformTimeout ||
    DioExceptionType.cancel ||
    DioExceptionType.unknown => NoticesFailureKind.unexpected,
  };
}

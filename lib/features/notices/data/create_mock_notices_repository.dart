import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:notice_board/features/notices/data/mock/device_connectivity.dart';
import 'package:notice_board/features/notices/data/mock/mock_api_config.dart';
import 'package:notice_board/features/notices/data/mock/mock_api_controls.dart';
import 'package:notice_board/features/notices/data/mock/mock_notices_adapter.dart';
import 'package:notice_board/features/notices/data/notices_repository_impl.dart';
import 'package:notice_board/features/notices/data/read_state_store.dart';
import 'package:notice_board/features/notices/domain/notices_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The seed file, declared as an asset in `pubspec.yaml`.
const String kNoticesSeedAsset = 'assets/data/notices.json';

/// The fake server's address. `.test` is reserved, so it can never resolve:
/// no request ever leaves the device.
const String kMockBaseUrl = 'https://mock.notice101.test';

/// Builds the repository the app runs on: a [Dio] client whose "network" is
/// the mock API, with read flags kept in `shared_preferences`.
///
/// [controls] is the debug switch; pass it only in debug builds (D-03).
/// The other parameters exist so tests can run without waiting or a device.
Future<NoticesRepository> createMockNoticesRepository({
  MockApiConfig config = const MockApiConfig(),
  MockApiControls? controls,
  OnlineCheck isOnline = deviceIsOnline,
  DateTime Function()? clock,
}) async {
  final preferences = await SharedPreferences.getInstance();
  final adapter = MockNoticesAdapter(
    loadSeed: () => rootBundle.loadString(kNoticesSeedAsset),
    store: SharedPreferencesReadStateStore(preferences),
    isOnline: isOnline,
    clock: clock,
    config: config,
    controls: controls,
  );
  final dio = Dio(BaseOptions(baseUrl: kMockBaseUrl))
    ..httpClientAdapter = adapter;
  return NoticesRepositoryImpl(dio);
}

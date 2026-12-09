import 'package:notice_board/features/notices/domain/api_debug_controls.dart';

/// The debug switch (D-03): make the next request fail or come back empty.
///
/// Each switch fires once and turns itself off. `main.dart` builds this only
/// in debug builds, so a release build has no way to make the mock fail.
class MockApiControls implements ApiDebugControls {
  /// The next `GET /notices` answers 500.
  @override
  bool failNextLoad = false;

  /// The next save (`POST .../read` or `POST /notices/read-all`) answers 500.
  @override
  bool failNextSave = false;

  /// The next `GET /notices` answers an empty list.
  @override
  bool emptyNextLoad = false;

  /// True once if [failNextLoad] was on, and turns it off.
  bool takeFailNextLoad() {
    final was = failNextLoad;
    failNextLoad = false;
    return was;
  }

  /// True once if [failNextSave] was on, and turns it off.
  bool takeFailNextSave() {
    final was = failNextSave;
    failNextSave = false;
    return was;
  }

  /// True once if [emptyNextLoad] was on, and turns it off.
  bool takeEmptyNextLoad() {
    final was = emptyNextLoad;
    emptyNextLoad = false;
    return was;
  }
}

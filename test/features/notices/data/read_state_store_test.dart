import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/read_state_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<SharedPreferencesReadStateStore> storeWith(
    Map<String, Object> initial,
  ) async {
    SharedPreferences.setMockInitialValues(initial);
    return SharedPreferencesReadStateStore(
      await SharedPreferences.getInstance(),
    );
  }

  test('starts empty on a fresh install', () async {
    final store = await storeWith(<String, Object>{});
    expect(await store.load(), isEmpty);
  });

  test('loads what an earlier run saved', () async {
    final store = await storeWith(<String, Object>{
      SharedPreferencesReadStateStore.key: <String>['n_003', 'n_001'],
    });
    expect(await store.load(), <String>{'n_001', 'n_003'});
  });

  test('save then load returns the same ids', () async {
    final store = await storeWith(<String, Object>{});

    await store.save(<String>{'n_002', 'n_001'});

    expect(await store.load(), <String>{'n_001', 'n_002'});
  });

  test('save replaces the stored set, it does not append', () async {
    final store = await storeWith(<String, Object>{});

    await store.save(<String>{'n_001', 'n_002'});
    await store.save(<String>{'n_003'});

    expect(await store.load(), <String>{'n_003'});
  });

  test(
    'a second store on the same preferences sees the saved ids (a restart)',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      await SharedPreferencesReadStateStore(prefs).save(<String>{'n_005'});

      final afterRestart = SharedPreferencesReadStateStore(prefs);

      expect(await afterRestart.load(), <String>{'n_005'});
    },
  );

  test('the returned set cannot change the store behind its back', () async {
    final store = await storeWith(<String, Object>{});
    await store.save(<String>{'n_001'});

    (await store.load()).add('n_999');

    expect(await store.load(), <String>{'n_001'});
  });
}

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/mock/device_connectivity.dart';

void main() {
  group('anyConnection (what connectivity_plus reports)', () {
    test('none means offline', () {
      expect(
        anyConnection(<ConnectivityResult>[ConnectivityResult.none]),
        isFalse,
      );
    });

    test('an empty report means offline', () {
      expect(anyConnection(<ConnectivityResult>[]), isFalse);
    });

    test('wifi, mobile, ethernet and vpn mean online', () {
      for (final result in <ConnectivityResult>[
        ConnectivityResult.wifi,
        ConnectivityResult.mobile,
        ConnectivityResult.ethernet,
        ConnectivityResult.vpn,
      ]) {
        expect(
          anyConnection(<ConnectivityResult>[result]),
          isTrue,
          reason: '$result',
        );
      }
    });

    test('one working connection among several is enough', () {
      expect(
        anyConnection(<ConnectivityResult>[
          ConnectivityResult.none,
          ConnectivityResult.wifi,
        ]),
        isTrue,
      );
    });
  });
}

import 'package:connectivity_plus/connectivity_plus.dart';

/// Whether a `connectivity_plus` report means the device has some connection.
///
/// An empty report counts as offline. Note this sees network interfaces (Wi-Fi,
/// mobile data), not whether the internet is really reachable (D-02).
bool anyConnection(List<ConnectivityResult> results) =>
    results.any((result) => result != ConnectivityResult.none);

/// Asks the device. The mock calls this on every request.
Future<bool> deviceIsOnline() async =>
    anyConnection(await Connectivity().checkConnectivity());

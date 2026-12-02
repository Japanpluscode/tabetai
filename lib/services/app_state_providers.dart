import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../core/version.dart';

/// True when the installed version is older than Remote Config `minVersion`.
final forceUpdateProvider = FutureProvider<bool>((_) async {
  try {
    final rc = FirebaseRemoteConfig.instance;
    await rc.setDefaults(const {'minVersion': '0.0.0'});
    await rc.setConfigSettings(RemoteConfigSettings(fetchTimeout: const Duration(seconds: 10), minimumFetchInterval: const Duration(hours: 1)));
    await rc.fetchAndActivate();
    final info = await PackageInfo.fromPlatform();
    return isOlderVersion(info.version, rc.getString('minVersion'));
  } catch (_) {
    return false; // never lock users out because the check failed
  }
});

/// True while the device has a network connection.
final onlineProvider = StreamProvider<bool>((_) async* {
  final c = Connectivity();
  yield !(await c.checkConnectivity()).contains(ConnectivityResult.none);
  yield* c.onConnectivityChanged.map((r) => !r.contains(ConnectivityResult.none));
});

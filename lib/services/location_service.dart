import 'package:geolocator/geolocator.dart';
import '../core/constants.dart';
import '../models/models.dart';

enum LocStatus { ok, denied, deniedForever, serviceOff }

class LocationService {
  static Future<LocStatus> status({bool request = false}) async {
    if (!await Geolocator.isLocationServiceEnabled()) return LocStatus.serviceOff;
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied && request) p = await Geolocator.requestPermission();
    if (p == LocationPermission.deniedForever) return LocStatus.deniedForever;
    if (p == LocationPermission.denied) return LocStatus.denied;
    return LocStatus.ok;
  }

  /// Fresh high-accuracy fix. Throws AppError(WEAK_GPS | MOCK_LOCATION).
  static Future<Position> fix() async {
    final end = DateTime.now().add(const Duration(seconds: 30));
    Position? last;
    while (DateTime.now().isBefore(end)) {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: const Duration(seconds: 8),
      );
      if (pos.isMocked) throw AppError('MOCK_LOCATION');
      last = pos;
      if (pos.accuracy <= K.maxGpsAccuracy) return pos;
      await Future<void>.delayed(const Duration(seconds: 3));
    }
    if (last == null) throw AppError('WEAK_GPS');
    throw AppError('WEAK_GPS');
  }

  static double distance(double lat1, double lng1, double lat2, double lng2) =>
      Geolocator.distanceBetween(lat1, lng1, lat2, lng2);

  static Future<void> openAppSettings() => Geolocator.openAppSettings();
  static Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}

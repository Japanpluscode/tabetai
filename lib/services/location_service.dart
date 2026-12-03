import 'package:geolocator/geolocator.dart';
import '../core/cities.dart';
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

  /// The city where the phone is now (coarse fix is enough). `city` is null when location is not allowed.
  static Future<({String? city, LocStatus status})> currentCity() async {
    final st = await status(request: true);
    if (st != LocStatus.ok) return (city: null, status: st);
    final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.low, timeLimit: const Duration(seconds: 12));
    return (city: nearestCity(pos.latitude, pos.longitude), status: st);
  }

  static double distance(double lat1, double lng1, double lat2, double lng2) =>
      Geolocator.distanceBetween(lat1, lng1, lat2, lng2);

  static Future<void> openAppSettings() => Geolocator.openAppSettings();
  static Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}

import 'dart:io';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../core/constants.dart';
import '../models/models.dart';
import 'device_id.dart';

/// Every rule is decided by the server. The app only sends data and shows the result.
class ScanService {
  final _fn = FirebaseFunctions.instanceFor(region: K.region);

  Future<T> _call<T>(String name, Map<String, dynamic> data, T Function(Map<String, dynamic>) map) async {
    try {
      final r = await _fn.httpsCallable(name).call<Map<dynamic, dynamic>>(data);
      return map(Map<String, dynamic>.from(r.data));
    } on FirebaseFunctionsException catch (e) {
      // The server puts the stable error code in e.details['code'] or e.message.
      final details = e.details;
      final code = (details is Map && details['code'] is String) ? details['code'] as String : (e.message ?? 'GENERIC');
      throw AppError(code, details is Map ? Map<String, dynamic>.from(details) : {});
    }
  }

  /// Step 1: run all eligibility checks (3.1) on the server before opening the camera.
  Future<Map<String, dynamic>> checkEligibility(String rid, double lat, double lng, double acc, {String? couponId}) async {
    final device = await DeviceIdService.get();
    return _call('checkScanEligibility', {'rid': rid, 'lat': lat, 'lng': lng, 'accuracy': acc, 'deviceId': device, if (couponId != null) 'couponId': couponId}, (m) {
      if (m['ok'] != true) throw AppError((m['code'] ?? 'GENERIC') as String, m);
      return m;
    });
  }

  /// Step 2: after reading the QR.
  Future<StartVisitResult> startVisit({
    required String rid,
    required String qrToken,
    required double lat,
    required double lng,
    required double acc,
    required String deviceId,
    String? couponId,
  }) =>
      _call('startVisit', {
        'rid': rid,
        'qrToken': qrToken,
        'lat': lat,
        'lng': lng,
        'accuracy': acc,
        'deviceId': deviceId,
        if (couponId != null) 'couponId': couponId,
      }, (m) => StartVisitResult(m['visitId'] as String, (m['percent'] as num).toInt(),
          DateTime.fromMillisecondsSinceEpoch((m['expiresAt'] as num).toInt())));

  /// Throws AppError('BELOW_MINIMUM', {billTotal, minPurchase}) when the server's bill reading is
  /// under the restaurant minimum. The visit is not consumed and no stamp is added.
  /// Step 3: upload the live bill photo, then ask the server to read and apply it.
  Future<BillResult> submitBill(String visitId, File? photo, int amount, {bool noBill = false}) async {
    final path = 'visits/$visitId/bill.jpg';
    if (!noBill && photo != null) {
      await FirebaseStorage.instance.ref(path).putFile(photo, SettableMetadata(contentType: 'image/jpeg'));
    }
    return _call('submitBill', {'visitId': visitId, 'amount': amount, 'billPath': noBill ? '' : path, 'noBill': noBill}, (m) => BillResult(
          (m['billTotal'] as num).toInt(),
          (m['discountAmount'] as num).toInt(),
          (m['payable'] as num).toInt(),
          ((m['stampCount'] ?? 0) as num).toInt(),
          m['couponCreated'] == true,
          m['flagged'] == true,
        ));
  }

  Future<void> cancelStarted(String visitId) =>
      _call('cancelStartedVisit', {'visitId': visitId}, (_) {});

  Future<void> submitRating(String visitId, int stars, String comment, {List<String> tags = const [], bool discountOk = true}) =>
      _call('submitRating', {'visitId': visitId, 'stars': stars, 'comment': comment, 'tags': tags, 'discountOk': discountOk}, (_) {});

  Future<String> submitReport(String? visitId, String category, String text) =>
      _call('submitReport', {'visitId': visitId, 'category': category, 'text': text},
          (m) => (m['refNumber'] ?? '') as String);

  Future<void> deleteAccount(String smsCode) => _call('deleteAccount', {'smsCode': smsCode}, (_) {});
}

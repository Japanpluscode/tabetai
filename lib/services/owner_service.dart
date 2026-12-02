import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../core/constants.dart';
import '../models/models.dart';

/// Result of rotateQrSlot.
class QrSlot {
  final String payload;
  final DateTime validUntil;
  const QrSlot(this.payload, this.validUntil);
}

/// Restaurant-side writes. Amount and discount changes go through Cloud Functions; dishes are written
/// directly (allowed by the security rules for the owner and staff).
class OwnerService {
  final _fn = FirebaseFunctions.instanceFor(region: K.region);
  final _db = FirebaseFirestore.instance;

  Future<T> _call<T>(String name, Map<String, dynamic> data, T Function(Map<String, dynamic>) map) async {
    try {
      final r = await _fn.httpsCallable(name).call<Map<dynamic, dynamic>>(data);
      return map(Map<String, dynamic>.from(r.data));
    } on FirebaseFunctionsException catch (e) {
      final d = e.details;
      final code = (d is Map && d['code'] is String) ? d['code'] as String : (e.message ?? 'GENERIC');
      throw AppError(code, d is Map ? Map<String, dynamic>.from(d) : {});
    }
  }

  Future<void> editVisitAmount(String visitId, int newAmount, String reason) =>
      _call('editVisitAmount', {'visitId': visitId, 'newAmount': newAmount, 'reason': reason}, (_) {});

  Future<void> cancelVisit(String visitId, String reason) =>
      _call('cancelVisit', {'visitId': visitId, 'reason': reason}, (_) {});

  /// Returns the date the change takes effect (the 1st of a month), as the server sends it.
  Future<String> scheduleDiscountChange(String rid, int percent, List<int> days, int minPurchase) => _call(
      'scheduleDiscountChange',
      {'rid': rid, 'percent': percent, 'days': days, 'minPurchase': minPurchase},
      (m) => (m['effectiveOn'] ?? '').toString());

  Future<QrSlot> rotateQrSlot(String rid) => _call('rotateQrSlot', {'rid': rid},
      (m) => QrSlot(m['payload'] as String, DateTime.fromMillisecondsSinceEpoch((m['validUntil'] as num).toInt())));

  CollectionReference<Map<String, dynamic>> _dishes(String rid) =>
      _db.collection('restaurants').doc(rid).collection('dishes');

  Future<void> addDish(String rid, String name, int price, int order) =>
      _dishes(rid).add({'name': name, 'price': price, 'hidden': false, 'order': order});

  Future<void> updateDish(String rid, String id, {String? name, int? price, bool? hidden}) {
    final m = <String, dynamic>{};
    if (name != null) m['name'] = name;
    if (price != null) m['price'] = price;
    if (hidden != null) m['hidden'] = hidden;
    return _dishes(rid).doc(id).update(m);
  }

  Future<void> reorderDishes(String rid, List<String> idsInOrder) async {
    final b = _db.batch();
    for (var i = 0; i < idsInOrder.length; i++) {
      b.update(_dishes(rid).doc(idsInOrder[i]), {'order': i});
    }
    await b.commit();
  }
}

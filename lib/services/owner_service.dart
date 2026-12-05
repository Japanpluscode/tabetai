import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../core/constants.dart';
import '../core/demo.dart';
import '../models/models.dart';

/// The restaurant's permanent QR.
class QrInfo {
  final String payload;
  final int version;
  const QrInfo(this.payload, this.version);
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

  /// The bill photo (JPEG bytes), or null when the amount was typed in or the photo is gone.
  Future<Uint8List?> billPhoto(String visitId) => _call('getBillPhoto', {'visitId': visitId}, (m) {
        final p = m['photo'];
        return p is String && p.isNotEmpty ? base64Decode(p) : null;
      });

  Future<void> confirmVisit(String visitId) => _call('confirmVisit', {'visitId': visitId}, (_) {});

  Future<void> cancelVisit(String visitId, String reason) =>
      _call('cancelVisit', {'visitId': visitId, 'reason': reason}, (_) {});

  /// Returns the date the change takes effect (the 1st of a month), as the server sends it.
  Future<String> scheduleDiscountChange(String rid, Map<int, int> dayPercents, int minPurchase) => _call(
      'scheduleDiscountChange',
      {'rid': rid, 'dayPercents': {for (final e in dayPercents.entries) '${e.key}': e.value}, 'days': (dayPercents.keys.toList()..sort()), 'minPurchase': minPurchase},
      (m) => (m['effectiveOn'] ?? '').toString());

  Future<void> cancelDiscountChange(String rid) => _call('cancelDiscountChange', {'rid': rid}, (_) {});

  Future<QrInfo> getQr(String rid) => demoActive && rid == demoRid ? Future.value(const QrInfo('tabetai://r/demo1?v=1&sig=demo', 1)) : _call('getRestaurantQr', {'rid': rid}, (m) => QrInfo(m['payload'] as String, (m['version'] as num).toInt()));

  /// The old printed code stops working at once.
  Future<QrInfo> regenerateQr(String rid) => demoActive && rid == demoRid ? Future.value(QrInfo('tabetai://r/demo1?v=${DateTime.now().millisecondsSinceEpoch % 1000}&sig=demo', 2)) : _call('regenerateRestaurantQr', {'rid': rid}, (m) => QrInfo(m['payload'] as String, (m['version'] as num).toInt()));

  CollectionReference<Map<String, dynamic>> _dishes(String rid) =>
      _db.collection('restaurants').doc(rid).collection('dishes');

  Future<void> addDish(String rid, String name, int price, int order, {String description = '', String category = 'main', String photo = ''}) async {
    if (demoActive && rid == demoRid) return DemoDishStore.add(name, price, order, description, category, photo);
    await _dishes(rid).add({'name': name, 'price': price, 'hidden': false, 'order': order, 'description': description, 'category': category, 'photo': photo});
  }

  Future<void> deleteDish(String rid, String id) async {
    if (demoActive && rid == demoRid) return DemoDishStore.remove(id);
    await _dishes(rid).doc(id).delete();
  }

  Future<void> updateDish(String rid, String id, {String? name, int? price, bool? hidden, String? description, String? category, String? photo}) async {
    if (demoActive && rid == demoRid) return DemoDishStore.update(id, name: name, price: price, hidden: hidden, description: description, category: category, photo: photo);
    final m = <String, dynamic>{};
    if (photo != null) m['photo'] = photo;
    if (description != null) m['description'] = description;
    if (category != null) m['category'] = category;
    if (name != null) m['name'] = name;
    if (price != null) m['price'] = price;
    if (hidden != null) m['hidden'] = hidden;
    await _dishes(rid).doc(id).update(m);
  }

  Future<void> reorderDishes(String rid, List<String> idsInOrder) async {
    final b = _db.batch();
    for (var i = 0; i < idsInOrder.length; i++) {
      b.update(_dishes(rid).doc(idsInOrder[i]), {'order': i});
    }
    await b.commit();
  }

  // ---- restaurant registration and profile
  Future<String> registerRestaurant(Map<String, dynamic> data) => _call('registerRestaurant', data, (m) => m['rid'] as String);

  Future<void> replyToReview(String visitId, String text) => _call('replyToReview', {'visitId': visitId, 'text': text}, (_) {});

  Future<void> reportReview(String visitId, String reason) => _call('reportReview', {'visitId': visitId, 'reason': reason}, (_) {});

  /// Profile fields the owner may change directly (discount fields go through scheduleDiscountChange).
  Future<void> updateRestaurant(String rid, Map<String, dynamic> fields) => _db.collection('restaurants').doc(rid).update(fields);

  Future<String> uploadPhoto(String rid, File f) async {
    if (demoActive && rid == demoRid) return '';
    final ref = FirebaseStorage.instance.ref('restaurants/$rid/photo_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await ref.putFile(f, SettableMetadata(contentType: 'image/jpeg'));
    return ref.getDownloadURL();
  }

  /// Private: nobody can read it from the app.
  Future<String> uploadLicense(String rid, File f) async {
    final path = 'restaurant-private/$rid/license.jpg';
    await FirebaseStorage.instance.ref(path).putFile(f, SettableMetadata(contentType: 'image/jpeg'));
    return path;
  }
}

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/constants.dart';
import '../models/models.dart';

/// One application waiting for approval, with the ownership details the admin must check.
class PendingRestaurant {
  final String rid, nameJa, nameEn, category, address, phone, ownerRole, businessName, corporateNumber, licenseUrl;
  final int percent, minPurchase;
  final List<int> days;
  const PendingRestaurant({
    required this.rid, required this.nameJa, required this.nameEn, required this.category, required this.address, required this.phone,
    required this.ownerRole, required this.businessName, required this.corporateNumber, required this.licenseUrl,
    required this.percent, required this.minPurchase, required this.days,
  });
  factory PendingRestaurant.fromMap(Map<String, dynamic> m) => PendingRestaurant(
        rid: m['rid'] as String,
        nameJa: (m['nameJa'] ?? '') as String,
        nameEn: (m['nameEn'] ?? '') as String,
        category: (m['category'] ?? '') as String,
        address: (m['address'] ?? '') as String,
        phone: (m['phone'] ?? '') as String,
        ownerRole: (m['ownerRole'] ?? '') as String,
        businessName: (m['businessName'] ?? '') as String,
        corporateNumber: (m['corporateNumber'] ?? '') as String,
        licenseUrl: (m['licenseUrl'] ?? '') as String,
        percent: ((m['percent'] ?? 0) as num).toInt(),
        minPurchase: ((m['minPurchase'] ?? 0) as num).toInt(),
        days: [for (final d in (m['discountDays'] as List? ?? const [])) (d as num).toInt()],
      );
}

class AdminService {
  late final _fn = FirebaseFunctions.instanceFor(region: K.region);

  Future<Map<String, dynamic>> _call(String name, [Map<String, dynamic> data = const {}]) async {
    try {
      final r = await _fn.httpsCallable(name).call<Map<dynamic, dynamic>>(data);
      return Map<String, dynamic>.from(r.data);
    } on FirebaseFunctionsException catch (e) {
      final d = e.details;
      final code = (d is Map && d['code'] is String) ? d['code'] as String : (e.message ?? 'GENERIC');
      throw AppError(code, d is Map ? Map<String, dynamic>.from(d) : {});
    }
  }

  Future<List<PendingRestaurant>> pending() async {
    final r = await _call('adminListPendingRestaurants');
    return [for (final x in (r['items'] as List)) PendingRestaurant.fromMap(Map<String, dynamic>.from(x as Map))];
  }

  Future<void> approve(String rid) => _call('adminApproveRestaurant', {'rid': rid});
  Future<void> reject(String rid, String reason) => _call('adminRejectRestaurant', {'rid': rid, 'reason': reason});

  /// True when the signed-in account carries the `admin` claim.
  static Future<bool> isAdmin() async {
    try {
      final t = await FirebaseAuth.instance.currentUser?.getIdTokenResult();
      return t?.claims?['admin'] == true;
    } catch (_) {
      return false;
    }
  }
}

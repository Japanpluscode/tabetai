import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';

/// Read-only Firestore access. All writes go through Cloud Functions (see scan_service.dart).
class Repo {
  final _db = FirebaseFirestore.instance;
  String get uid => FirebaseAuth.instance.currentUser!.uid;

  /// Keeps a Firestore listener alive: if it fails (rules not ready yet, network), report [onError] and try again.
  /// Without this, one failed listener would stay broken until the app is restarted.
  Stream<T> _resilient<T>(String uid, Stream<T> Function() make, T onError) async* {
    while (FirebaseAuth.instance.currentUser?.uid == uid) {
      try {
        await for (final v in make()) {
          yield v;
        }
        return;
      } catch (_) {
        yield onError;
        await Future<void>.delayed(const Duration(seconds: 3));
      }
    }
  }

  /// null when signed out or not known yet; otherwise whether the profile document exists.
  Stream<bool?> profileExists() => FirebaseAuth.instance.authStateChanges().asyncExpand((u) => u == null
      ? Stream<bool?>.value(null)
      : _resilient<bool?>(u.uid, () => _db.collection('users').doc(u.uid).snapshots().map<bool?>((s) => s.exists), null));

  Stream<AppUser> user() {
    final id = uid;
    return _resilient<AppUser?>(id, () => _db.collection('users').doc(id).snapshots().map(AppUser.fromDoc), null).where((u) => u != null).cast<AppUser>();
  }

  Stream<List<Restaurant>> restaurants() => _db
      .collection('restaurants')
      .where('status', isEqualTo: 'approved')
      .limit(200)
      .snapshots()
      .map((s) => s.docs.map(Restaurant.fromDoc).toList());

  Stream<Restaurant> restaurant(String id) =>
      _db.collection('restaurants').doc(id).snapshots().map(Restaurant.fromDoc);

  Stream<List<Dish>> dishes(String rid) => _db
      .collection('restaurants')
      .doc(rid)
      .collection('dishes')
      .where('hidden', isEqualTo: false)
      .orderBy('order')
      .snapshots()
      .map((s) => s.docs
          .map((d) => Dish((d.data()['name'] ?? '') as String, ((d.data()['price'] ?? 0) as num).toInt(),
              id: d.id,
              description: (d.data()['description'] ?? '') as String,
              category: (d.data()['category'] ?? 'main') as String,
              photo: (d.data()['photo'] ?? '') as String))
          .toList());

  Stream<List<Visit>> myVisits() => _db
      .collection('visits')
      .where('uid', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => s.docs.map(Visit.fromDoc).toList());

  Stream<Visit> visit(String id) => _db.collection('visits').doc(id).snapshots().map(Visit.fromDoc);

  Stream<List<StampCard>> myStamps() {
    final now = DateTime.now().toUtc().add(const Duration(hours: 9));
    final month = '${now.year}${now.month.toString().padLeft(2, '0')}';
    return _db
        .collection('stamps')
        .where('uid', isEqualTo: uid)
        .where('month', isEqualTo: month)
        .snapshots()
        .map((s) => s.docs.map(StampCard.fromDoc).toList());
  }

  Stream<List<Coupon>> myCoupons() => _db
      .collection('coupons')
      .where('uid', isEqualTo: uid)
      .orderBy('expiresAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Coupon.fromDoc).toList());

  Stream<List<AppNotification>> notifications() => _db
      .collection('users')
      .doc(uid)
      .collection('notifications')
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => s.docs.map(AppNotification.fromDoc).toList());

  Future<void> markAllRead() async {
    final q = await _db.collection('users').doc(uid).collection('notifications').where('read', isEqualTo: false).get();
    final b = _db.batch();
    for (final d in q.docs) {
      b.update(d.reference, {'read': true});
    }
    await b.commit();
  }

  Future<void> deleteNotification(String id) =>
      _db.collection('users').doc(uid).collection('notifications').doc(id).delete();

  /// Only these fields may be written by the client (see security rules).
  Future<void> updateProfile({String? name, String? email, String? avatar, String? lang, Map<String, dynamic>? notifPrefs, String? gender, String? ageRange}) {
    final m = <String, dynamic>{};
    if (name != null) m['name'] = name;
    if (email != null) m['email'] = email;
    if (avatar != null) m['avatar'] = avatar;
    if (lang != null) m['lang'] = lang;
    if (gender != null) m['gender'] = gender;
    if (ageRange != null) m['ageRange'] = ageRange;
    if (notifPrefs != null) m['notifPrefs'] = notifPrefs;
    return _db.collection('users').doc(uid).update(m);
  }
}

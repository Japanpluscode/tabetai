import 'package:cloud_firestore/cloud_firestore.dart';

DateTime _dt(dynamic v) {
  if (v is Timestamp) return v.toDate();
  if (v is DateTime) return v;
  return DateTime.fromMillisecondsSinceEpoch(0);
}

class AppUser {
  final String uid, name, phone, email, lang, role, avatar;
  final String gender, ageRange; // optional, '' = not told
  final int freeViews;
  final String subStatus; // none | active | grace | expired
  final DateTime? subExpires;
  final Map<String, dynamic> notifPrefs;
  /// Phones that proved (by SMS code) they belong to the account owner.
  final List<String> trustedDeviceIds;
  AppUser({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    required this.lang,
    required this.role,
    this.avatar = '',
    this.gender = '',
    this.ageRange = '',
    required this.freeViews,
    required this.subStatus,
    required this.subExpires,
    required this.notifPrefs,
    this.trustedDeviceIds = const [],
  });
  bool get subscribed => subStatus == 'active' || subStatus == 'grace';
  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final sub = (m['subscription'] as Map?) ?? {};
    return AppUser(
      uid: d.id,
      name: (m['name'] ?? '') as String,
      phone: (m['phone'] ?? '') as String,
      email: (m['email'] ?? '') as String,
      lang: (m['lang'] ?? 'en') as String,
      role: (m['role'] ?? 'customer') as String,
      avatar: (m['avatar'] ?? '') as String,
      gender: (m['gender'] ?? '') as String,
      ageRange: (m['ageRange'] ?? '') as String,
      freeViews: (m['freeViews'] ?? 0) as int,
      subStatus: (sub['status'] ?? 'none') as String,
      subExpires: sub['expiresAt'] == null ? null : _dt(sub['expiresAt']),
      notifPrefs: Map<String, dynamic>.from((m['notifPrefs'] as Map?) ?? {}),
      trustedDeviceIds: [for (final d in (m['trustedDeviceIds'] as List?) ?? const []) d as String],
    );
  }
}

class Dish {
  final String id, name, description, category, photo; // category: main | starter | dessert | drinks
  final int price;
  Dish(this.name, this.price, {this.id = '', this.description = '', this.category = 'main', this.photo = ''});
}

/// Short tags a customer can pick when rating (also the breakdown bars on the restaurant page).
const ratingTags = ['great_food', 'good_value', 'friendly_staff', 'fast_service', 'discount_easy'];

/// A public review on the restaurant page.
class Review {
  final String id, uid, name, comment;
  final int stars;
  final List<String> tags;
  final DateTime createdAt;
  const Review(this.id, this.uid, this.name, this.stars, this.comment, this.tags, this.createdAt);
  factory Review.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Review(d.id, (m['uid'] ?? '') as String, (m['name'] ?? '') as String, ((m['stars'] ?? 0) as num).toInt(),
        (m['comment'] ?? '') as String, [for (final t in (m['tags'] as List?) ?? const []) t as String], _dt(m['createdAt']));
  }
}

class Restaurant {
  final String id, nameJa, nameEn, category, address, photo, status;
  final double lat, lng, radiusM, ratingAvg;
  final int percent, ratingCount, minPurchase; // minPurchase: 500 or 1000 (JPY)
  final String plan; // free | premium
  final String premiumPlan; // monthly | yearly | ''
  final DateTime? premiumExpires;
  final String phone;
  final List<String> photos;
  final Map<String, dynamic>? pendingChange; // {percent, days, effectiveOn, minPurchase?}
  final List<int> discountDays; // 0 = Sunday ... 6 = Saturday
  final Map<String, dynamic> hours;
  final Map<String, int> tagCounts;
  final Map<int, int> dayPercents; // weekday (0 = Sunday) -> percent; empty on old data
  final List<String> cuisines;
  final int priceRange; // 1..3
  final String website, description, postalCode, prefecture, city, street, building, station;
  final DateTime? createdAt, lastChangeAt, prevChangeAt;
  Restaurant({
    required this.id,
    required this.nameJa,
    required this.nameEn,
    required this.category,
    required this.address,
    required this.photo,
    required this.status,
    required this.lat,
    required this.lng,
    required this.radiusM,
    required this.ratingAvg,
    required this.percent,
    required this.ratingCount,
    required this.minPurchase,
    required this.discountDays,
    required this.hours,
    this.plan = 'free',
    this.premiumPlan = '',
    this.premiumExpires,
    this.phone = '',
    this.photos = const [],
    this.pendingChange,
    this.tagCounts = const {},
    this.dayPercents = const {},
    this.cuisines = const [],
    this.priceRange = 2,
    this.website = '',
    this.description = '',
    this.postalCode = '',
    this.prefecture = '',
    this.city = '',
    this.street = '',
    this.building = '',
    this.station = '',
    this.createdAt,
    this.lastChangeAt,
    this.prevChangeAt,
  });
  /// When the current discount started (while a change is waiting, the one before it).
  DateTime? get discountSince => pendingChange != null ? (prevChangeAt ?? createdAt) : (lastChangeAt ?? createdAt);
  /// The percent on a weekday (0 = Sunday): its own, or the single old percent.
  int percentOn(int dow) => dayPercents[dow] ?? percent;
  /// What to show on a card right now: today's percent on a discount day, else the best one.
  int percentNow() {
    final n = DateTime.now().toUtc().add(const Duration(hours: 9));
    return discountDays.contains(n.weekday % 7) ? percentOn(n.weekday % 7) : percent;
  }
  String name(String lang) => (lang == 'ja' || nameEn.isEmpty) ? nameJa : nameEn;

  /// Display only. The server decides. [jstNow] must already be in JST.
  bool isDiscountDay(DateTime jstNow) => discountDays.contains(jstNow.weekday % 7);

  factory Restaurant.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final photos = (m['photos'] as List?) ?? const [];
    return Restaurant(
      id: d.id,
      nameJa: (m['nameJa'] ?? '') as String,
      nameEn: (m['nameEn'] ?? '') as String,
      category: (m['category'] ?? '') as String,
      address: (m['address'] ?? '') as String,
      photo: photos.isEmpty ? '' : photos.first as String,
      status: (m['status'] ?? 'pending') as String,
      lat: ((m['lat'] ?? 0) as num).toDouble(),
      lng: ((m['lng'] ?? 0) as num).toDouble(),
      radiusM: ((m['radiusM'] ?? 100) as num).toDouble(),
      ratingAvg: ((m['ratingAvg'] ?? 0) as num).toDouble(),
      percent: ((m['percent'] ?? 0) as num).toInt(),
      ratingCount: ((m['ratingCount'] ?? 0) as num).toInt(),
      minPurchase: ((m['minPurchase'] ?? 1000) as num).toInt(),
      discountDays: List<int>.from((m['discountDays'] as List?) ?? const []),
      hours: Map<String, dynamic>.from((m['hours'] as Map?) ?? {}),
      plan: (m['plan'] ?? 'free') as String,
      premiumPlan: (m['premium'] is Map ? (m['premium'] as Map)['plan'] : null) as String? ?? '',
      premiumExpires: (m['premium'] is Map && (m['premium'] as Map)['expiresAt'] is Timestamp) ? ((m['premium'] as Map)['expiresAt'] as Timestamp).toDate() : null,
      phone: (m['phone'] ?? '') as String,
      photos: [for (final p in photos) p as String],
      pendingChange: m['pendingChange'] == null ? null : Map<String, dynamic>.from(m['pendingChange'] as Map),
      tagCounts: {for (final e in ((m['tagCounts'] as Map?) ?? const {}).entries) e.key as String: (e.value as num).toInt()},
      dayPercents: {for (final e in ((m['dayPercents'] as Map?) ?? const {}).entries) int.parse(e.key.toString()): (e.value as num).toInt()},
      cuisines: [for (final c in (m['cuisines'] as List? ?? const [])) c as String],
      priceRange: ((m['priceRange'] ?? 2) as num).toInt(),
      website: (m['website'] ?? '') as String,
      description: (m['description'] ?? '') as String,
      postalCode: (m['postalCode'] ?? '') as String,
      prefecture: (m['prefecture'] ?? '') as String,
      city: (m['city'] ?? '') as String,
      street: (m['street'] ?? '') as String,
      building: (m['building'] ?? '') as String,
      station: (m['station'] ?? '') as String,
      createdAt: m['createdAt'] is Timestamp ? (m['createdAt'] as Timestamp).toDate() : null,
      lastChangeAt: m['lastDiscountChangeAt'] is Timestamp ? (m['lastDiscountChangeAt'] as Timestamp).toDate() : null,
      prevChangeAt: m['prevDiscountChangeAt'] is Timestamp ? (m['prevDiscountChangeAt'] as Timestamp).toDate() : null,
    );
  }
}

class Visit {
  final String id, rid, uid, status, kind;
  final int percent, billTotal, discountAmount, payable;
  final DateTime createdAt;
  final bool rated, needsReview;
  final List<String> flags;
  final String restaurantName;
  Visit({
    required this.id,
    required this.rid,
    required this.uid,
    required this.status,
    required this.kind,
    required this.percent,
    required this.billTotal,
    required this.discountAmount,
    required this.payable,
    required this.createdAt,
    required this.rated,
    required this.restaurantName,
    this.needsReview = false,
    this.flags = const [],
  });
  int get rateDaysLeft => (14 - DateTime.now().difference(createdAt).inDays).clamp(0, 14);
  bool get canRate =>
      !rated && status != 'cancelled' && DateTime.now().difference(createdAt).inDays < 14;
  factory Visit.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Visit(
      id: d.id,
      rid: (m['rid'] ?? '') as String,
      uid: (m['uid'] ?? '') as String,
      status: (m['status'] ?? '') as String,
      kind: (m['kind'] ?? 'discount') as String,
      percent: ((m['percent'] ?? 0) as num).toInt(),
      billTotal: ((m['billTotal'] ?? 0) as num).toInt(),
      discountAmount: ((m['discountAmount'] ?? 0) as num).toInt(),
      payable: ((m['payable'] ?? 0) as num).toInt(),
      createdAt: _dt(m['createdAt']),
      rated: m['ratedAt'] != null,
      restaurantName: (m['restaurantName'] ?? '') as String,
      needsReview: m['needsReview'] == true,
      flags: [for (final f in (m['flags'] as List?) ?? const []) f as String],
    );
  }
}

class StampCard {
  final String rid, restaurantName;
  final int count;
  StampCard(this.rid, this.restaurantName, this.count);
  factory StampCard.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return StampCard((m['rid'] ?? '') as String, (m['restaurantName'] ?? '') as String,
        ((m['count'] ?? 0) as num).toInt());
  }
}

class Coupon {
  final String id, rid, restaurantName, status;
  final int percent;
  final DateTime expiresAt;
  Coupon(this.id, this.rid, this.restaurantName, this.status, this.percent, this.expiresAt);
  bool get isAvailable => status == 'available' && expiresAt.isAfter(DateTime.now());
  factory Coupon.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Coupon(d.id, (m['rid'] ?? '') as String, (m['restaurantName'] ?? '') as String,
        (m['status'] ?? 'available') as String, ((m['percent'] ?? 25) as num).toInt(), _dt(m['expiresAt']));
  }
}

class AppNotification {
  final String id, type, title, body, link;
  final bool read;
  final DateTime createdAt;
  AppNotification(this.id, this.type, this.title, this.body, this.link, this.read, this.createdAt);
  factory AppNotification.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return AppNotification(
        d.id,
        (m['type'] ?? '') as String,
        (m['title'] ?? '') as String,
        (m['body'] ?? '') as String,
        (m['link'] ?? '') as String,
        (m['read'] ?? false) as bool,
        _dt(m['createdAt']));
  }
}

/// Result of server function startVisit.
class StartVisitResult {
  final String visitId;
  final int percent;
  final DateTime expiresAt;
  StartVisitResult(this.visitId, this.percent, this.expiresAt);
}

/// Result of server function submitBill.
class BillResult {
  final int billTotal, discountAmount, payable, stampCount;
  final bool couponCreated, flagged;
  BillResult(this.billTotal, this.discountAmount, this.payable, this.stampCount, this.couponCreated, this.flagged);
}

/// Thrown by services when the server refuses; [code] maps to a localized message.
class AppError implements Exception {
  final String code;
  final Map<String, dynamic> data;
  AppError(this.code, [this.data = const {}]);
  @override
  String toString() => 'AppError($code)';
}

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../models/owner_models.dart';
import '../services/providers.dart';
import '../services/translate_service.dart';

/// Demo data so every page can be seen filled (restaurants, photos, receipts, stamps, coupons, reviews,
/// the restaurant dashboard). Only in debug builds: a release build never shows it.
/// Turn it off while testing with real data: `flutter run --dart-define=DEMO=false`.
const _demoFlag = bool.fromEnvironment('DEMO', defaultValue: true);
bool get demoActive => kDebugMode && _demoFlag;

/// The restaurant the demo "restaurant app" opens.
const demoRid = 'demo1';

String _img(String seed, [int w = 900, int h = 600]) => 'https://picsum.photos/seed/$seed/$w/$h';
DateTime _ago(int days, [int hour = 12]) {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day, hour).subtract(Duration(days: days));
}

Map<String, dynamic> _hours([String open = '11:00', String close = '22:00']) => {
      for (var d = 0; d < 7; d++) '$d': [{'open': open, 'close': close}],
    };

Restaurant _r(String id, String ja, String en, String cat, String area, int pct, List<int> days, double lat, double lng,
        {double rating = 4.4, int count = 86, int min = 1000, int price = 2, String plan = 'free', String station = '', String desc = ''}) =>
    Restaurant(
      id: id,
      nameJa: ja,
      nameEn: en,
      category: cat,
      address: '$area, Tokyo',
      photo: _img(id),
      status: 'approved',
      lat: lat,
      lng: lng,
      radiusM: 50,
      ratingAvg: rating,
      percent: pct,
      ratingCount: count,
      minPurchase: min,
      discountDays: days,
      dayPercents: {for (final d in days) d: d == days.first ? pct : (pct - 2).clamp(15, 25)},
      hours: _hours(),
      plan: plan,
      premiumPlan: plan == 'premium' ? 'monthly' : '',
      premiumExpires: plan == 'premium' ? DateTime.now().add(const Duration(days: 20)) : null,
      phone: '03-1234-5678',
      photos: [_img('${id}a'), _img('${id}b'), _img('${id}c')],
      tagCounts: {'great_food': 31, 'good_value': 24, 'friendly_staff': 19, 'fast_service': 12, 'discount_easy': 28},
      cuisines: [cat],
      priceRange: price,
      website: 'https://example.com/$id',
      description: desc.isEmpty ? '$en is a friendly neighbourhood place in $area. Come hungry.' : desc,
      postalCode: '150-0002',
      prefecture: 'Tokyo',
      city: area,
      street: '1-2-3',
      station: station,
      createdAt: _ago(120),
      lastChangeAt: _ago(70),
    );

final List<Restaurant> demoRestaurants = [
  _r(demoRid, '麺屋 さくら', 'Menya Sakura', 'Ramen', 'Shibuya', 20, [2, 4], 35.6595, 139.7005, rating: 4.7, count: 128, plan: 'premium', station: 'Shibuya Station · 4 min', desc: 'Rich pork broth ramen and handmade noodles, a few steps from the station.'),
  _r('demo2', '鮨 青海', 'Sushi Aomi', 'Sushi', 'Ginza', 22, [1, 3], 35.6717, 139.7640, rating: 4.8, count: 214, price: 3, station: 'Ginza Station · 2 min'),
  _r('demo3', '焼肉 炎', 'Yakiniku Honoo', 'Yakiniku', 'Shinjuku', 25, [0, 6], 35.6938, 139.7034, rating: 4.5, count: 97, price: 3, station: 'Shinjuku Station · 6 min'),
  _r('demo4', '天ぷら 金子', 'Tempura Kaneko', 'Tempura', 'Asakusa', 18, [2, 5], 35.7148, 139.7967, rating: 4.6, count: 73, min: 500, station: 'Asakusa Station · 3 min'),
  _r('demo5', '居酒屋 まる', 'Izakaya Maru', 'Izakaya', 'Ebisu', 20, [3, 5], 35.6467, 139.7101, rating: 4.3, count: 152, min: 500, price: 2, station: 'Ebisu Station · 5 min'),
  _r('demo6', 'そば処 かえで', 'Soba Kaede', 'Soba & Udon', 'Ueno', 15, [1, 4], 35.7138, 139.7774, rating: 4.4, count: 61, min: 500, price: 1, station: 'Ueno Station · 7 min'),
  _r('demo7', 'カフェ ひなた', 'Cafe Hinata', 'Cafe', 'Daikanyama', 18, [0, 2], 35.6485, 139.7032, rating: 4.2, count: 44, min: 500, price: 1, station: 'Daikanyama Station · 3 min'),
  _r('demo8', 'とんかつ 勝', 'Tonkatsu Masaru', 'Tonkatsu', 'Roppongi', 22, [4, 6], 35.6628, 139.7313, rating: 4.5, count: 80, station: 'Roppongi Station · 5 min'),
];

Restaurant _byId(String id) => demoRestaurants.firstWhere((r) => r.id == id, orElse: () => demoRestaurants.first);

const _dishNames = {
  'Ramen': [('Tonkotsu ramen', 1100), ('Shoyu ramen', 1000), ('Spicy miso ramen', 1200), ('Gyoza (6)', 550), ('Chashu rice bowl', 600), ('Matcha ice', 450)],
  'Sushi': [('Chef nigiri set', 3800), ('Salmon roll', 900), ('Tuna sashimi', 1600), ('Miso soup', 300), ('Tamago', 400), ('Sake', 800)],
  'Yakiniku': [('Wagyu kalbi', 2200), ('Beef tongue', 1800), ('Bibimbap', 1100), ('Kimchi', 500), ('Salad', 600), ('Highball', 600)],
  'Tempura': [('Prawn tempura', 1500), ('Vegetable set', 1100), ('Tendon', 1400), ('Soba', 700), ('Matcha', 400), ('Beer', 700)],
  'Izakaya': [('Yakitori mix', 900), ('Karaage', 700), ('Edamame', 400), ('Sashimi plate', 1400), ('Highball', 550), ('Oolong tea', 400)],
  'Soba & Udon': [('Zaru soba', 850), ('Tempura udon', 1100), ('Duck soba', 1300), ('Tamago don', 650), ('Mochi', 400), ('Tea', 250)],
  'Cafe': [('Pancakes', 1100), ('Latte', 550), ('Cheesecake', 700), ('Club sandwich', 1000), ('Matcha latte', 600), ('Parfait', 900)],
  'Tonkatsu': [('Rosu katsu set', 1800), ('Hire katsu set', 1900), ('Katsu curry', 1400), ('Cabbage refill', 0), ('Miso soup', 250), ('Beer', 700)],
};

List<Dish> demoDishes(String rid) {
  final cat = _byId(rid).category;
  final names = _dishNames[cat] ?? _dishNames['Ramen']!;
  const cats = ['main', 'main', 'main', 'starter', 'dessert', 'drinks'];
  return [
    for (var i = 0; i < names.length; i++)
      Dish(names[i].$1, names[i].$2, id: 'dd$i', description: i < 3 ? 'House favourite, made fresh every day.' : '', category: cats[i], photo: _img('$rid-dish$i', 300, 300)),
  ];
}

List<Review> demoReviews(String rid) => [
      Review('rv1', 'u2', 'S. K.', 5, 'Best place in the area. The discount was applied with no fuss.', ['great_food', 'discount_easy'], _ago(2)),
      Review('rv2', 'u3', 'A. M.', 4, 'Great value and friendly staff. A bit of a wait at lunch.', ['good_value', 'friendly_staff'], _ago(6)),
      Review('rv3', 'u4', 'T. N.', 5, 'Came back for the second time this month. Worth it.', ['great_food', 'fast_service'], _ago(11)),
      Review('rv4', 'u5', 'Y. H.', 3, 'Good food, but it was crowded.', ['good_value'], _ago(19)),
    ];

Visit _v(String id, String rid, int days, int bill, int pct, {String status = 'approved', String kind = 'discount', bool rated = false, int hour = 13}) {
  final disc = bill * pct ~/ 100;
  return Visit(
    id: id,
    rid: rid,
    uid: 'demo-user',
    status: status,
    kind: kind,
    percent: pct,
    billTotal: bill,
    discountAmount: status == 'cancelled' ? 0 : disc,
    payable: status == 'cancelled' ? bill : bill - disc,
    createdAt: _ago(days, hour),
    rated: rated,
    restaurantName: _byId(rid).nameEn,
  );
}

final List<Visit> demoVisits = [
  _v('dv1', demoRid, 1, 2400, 20),
  _v('dv2', 'demo2', 3, 6800, 22, rated: true, hour: 19),
  _v('dv3', 'demo3', 5, 7200, 25, kind: 'coupon', hour: 20),
  _v('dv4', 'demo4', 8, 3100, 18, rated: true),
  _v('dv5', 'demo5', 10, 4500, 20, hour: 21),
  _v('dv6', demoRid, 15, 2200, 20, rated: true),
  _v('dv7', 'demo6', 18, 1900, 15, status: 'cancelled'),
  _v('dv8', 'demo7', 24, 1600, 18, rated: true),
  _v('dv9', 'demo8', 33, 5200, 22, hour: 19),
  _v('dv10', 'demo2', 41, 7400, 22, rated: true, hour: 20),
  _v('dv11', demoRid, 52, 2600, 20),
  _v('dv12', 'demo5', 63, 3900, 20, hour: 21),
];

final List<StampCard> demoStamps = [
  StampCard(demoRid, 'Menya Sakura', 3),
  StampCard('demo2', 'Sushi Aomi', 2),
  StampCard('demo5', 'Izakaya Maru', 1),
  StampCard('demo4', 'Tempura Kaneko', 4),
];

final List<Coupon> demoCoupons = [
  Coupon('dc1', 'demo3', 'Yakiniku Honoo', 'available', 25, DateTime.now().add(const Duration(days: 21))),
  Coupon('dc2', 'demo4', 'Tempura Kaneko', 'available', 25, DateTime.now().add(const Duration(days: 4))),
  Coupon('dc3', 'demo2', 'Sushi Aomi', 'used', 25, DateTime.now().subtract(const Duration(days: 8))),
  Coupon('dc4', 'demo6', 'Soba Kaede', 'available', 25, DateTime.now().subtract(const Duration(days: 3))),
];

final List<AppNotification> demoNotifications = [
  AppNotification('dn1', 'N1', 'Discount applied', 'You saved ¥480 at Menya Sakura.', '/receipt/dv1', false, _ago(1, 14)),
  AppNotification('dn2', 'N3', 'Coupon unlocked!', '25% off at Yakiniku Honoo, valid for 30 days.', '/coupons', false, _ago(5, 21)),
  AppNotification('dn3', 'N7', 'How was Sushi Aomi?', 'Rate your visit. You have 11 days left.', '/receipt/dv2', true, _ago(6, 10)),
  AppNotification('dn4', 'N11', 'Discount day today', 'Izakaya Maru gives 20% off today.', '/restaurant/demo5', true, _ago(9, 9)),
];

// ---- Restaurant app ----

/// Demo-only menu the restaurant app can add to, edit and remove (kept in memory).
class DemoDishStore {
  static final _items = <OwnerDish>[...demoOwnerDishes];
  static final _ctl = StreamController<List<OwnerDish>>.broadcast();
  static int _n = 100;
  static Stream<List<OwnerDish>> watch() async* {
    yield List.of(_items);
    yield* _ctl.stream;
  }

  static void _push() => _ctl.add(List.of(_items));
  static void add(String name, int price, int order, String description, String category, String photo) {
    _items.add(OwnerDish('nd${_n++}', name, price, order, false, description: description, category: category, photo: photo));
    _push();
  }

  static void remove(String id) {
    _items.removeWhere((d) => d.id == id);
    _push();
  }

  static void update(String id, {String? name, int? price, bool? hidden, String? description, String? category, String? photo}) {
    final i = _items.indexWhere((d) => d.id == id);
    if (i < 0) return;
    final d = _items[i];
    _items[i] = OwnerDish(d.id, name ?? d.name, price ?? d.price, d.order, hidden ?? d.hidden,
        description: description ?? d.description, category: category ?? d.category, photo: photo ?? d.photo);
    _push();
  }
}

final List<OwnerDish> demoOwnerDishes = [
  for (final e in demoDishes(demoRid).asMap().entries)
    OwnerDish('od${e.key}', e.value.name, e.value.price, e.key, false, description: e.value.description, category: e.value.category, photo: e.value.photo),
];

final List<OwnerVisit> demoOwnerVisits = () {
  const initials = ['S. K.', 'A. M.', 'T. N.', 'Y. H.', 'M. S.', 'K. T.', 'R. I.', 'H. O.'];
  final out = <OwnerVisit>[];
  for (var i = 0; i < 36; i++) {
    final days = i ~/ 2; // two visits a day
    final bill = 1800 + (i * 370) % 3200;
    final pct = i % 3 == 0 ? 22 : 20;
    final cancelled = i == 7 || i == 19;
    final noBill = i == 3 || i == 11;
    out.add(OwnerVisit(
      'ov$i',
      cancelled ? 'cancelled' : 'approved',
      i % 9 == 5 ? 'coupon' : 'discount',
      bill,
      cancelled ? 0 : bill * pct ~/ 100,
      noBill || i == 2,
      _ago(days, 11 + (i % 2) * 7),
      customerId: 'c${i % 8 + (i > 20 ? 8 : 0)}',
      customer: initials[i % initials.length],
      ref: 'TB-${4800 + i}',
      hasBill: !noBill,
      stamped: !cancelled && i % 9 != 5,
      createdCoupon: i == 12 || i == 27,
      percent: pct,
      gender: i % 7 == 0 ? '' : (i % 5 < 3 ? 'f' : 'm'),
      ageRange: i % 6 == 0 ? '' : const ['20s', '30s', '30s', '40s', '20s', 'u20', '50s'][i % 7],
    ));
  }
  return out;
}();

final List<OwnerReview> demoOwnerReviews = [
  OwnerReview('rv1', 5, 'Best ramen in Shibuya. The discount was applied with no fuss.', false, who: 'S. K.', createdAt: _ago(2), reply: 'Thank you! See you again.'),
  OwnerReview('rv2', 4, 'Great value and friendly staff. A bit of a wait at lunch.', false, who: 'A. M.', createdAt: _ago(6)),
  OwnerReview('rv3', 5, 'Came back for the second time this month.', false, who: 'T. N.', createdAt: _ago(11)),
  OwnerReview('rv4', 3, 'Good food, but it was crowded.', false, who: 'Y. H.', createdAt: _ago(19)),
  OwnerReview('rv5', 5, 'Rich broth, perfect noodles.', false, who: 'M. S.', createdAt: _ago(24)),
];

/// Overrides that put the demo data into every list the app shows.
List<Override> demoOverrides() => [
      restaurantsProvider.overrideWith((ref) => Stream.value(demoRestaurants)),
      restaurantProvider.overrideWith((ref, id) => Stream.value(_byId(id))),
      dishesProvider.overrideWith((ref, id) => Stream.value(demoDishes(id))),
      translateServiceProvider.overrideWith((ref) => _DemoTranslate()),
      reviewsProvider.overrideWith((ref, id) => Stream.value(demoReviews(id))),
      visitsProvider.overrideWith((ref) => Stream.value(demoVisits)),
      visitProvider.overrideWith((ref, id) => Stream.value(demoVisits.firstWhere((v) => v.id == id, orElse: () => demoVisits.first))),
      stampsProvider.overrideWith((ref) => Stream.value(demoStamps)),
      couponsProvider.overrideWith((ref) => Stream.value(demoCoupons)),
      notificationsProvider.overrideWith((ref) => Stream.value(demoNotifications)),
      ownerRestaurantIdProvider.overrideWith((ref) async => demoRid),
      ownerDishesProvider.overrideWith((ref, rid) => DemoDishStore.watch()),
      ownerVisitsProvider.overrideWith((ref, rid) => Stream.value(demoOwnerVisits)),
      ownerReviewsProvider.overrideWith((ref, rid) => Stream.value(demoOwnerReviews)),
      visitHistoryProvider.overrideWith((ref, id) => Stream.value([VisitEvent('confirm', _ago(1, 15))])),
      nearCouponProvider.overrideWith((ref, rid) => Stream.value(2)),
    ];

/// Demo only: pretends to translate, so the "See in English" button can be tried without the server.
class _DemoTranslate extends TranslateService {
  @override
  Future<Map<String, String>> fetch(String rid, String kind) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (kind == 'menu') {
      return {
        for (final d in demoDishes(rid)) ...{'${d.id}.name': '${d.name} (EN)', if (d.description.isNotEmpty) '${d.id}.description': '${d.description} (EN)'},
      };
    }
    return {for (final r in demoReviews(rid)) r.id: '${r.comment} (EN)'};
  }
}

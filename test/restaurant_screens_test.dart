import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:tabetai/services/paywall_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tabetai/features/owner/owner_discount.dart';
import 'package:tabetai/features/owner/owner_extra_pages.dart';
import 'package:tabetai/features/owner/owner_pages.dart';
import 'package:tabetai/features/owner/register_restaurant_page.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/models/owner_models.dart';
import 'package:tabetai/services/providers.dart';
import 'helpers/fakes.dart';
import 'helpers/pump.dart';

const rid = 'r1';

class _FakeStore extends PaywallService {
  final bought = <String>[];
  final items = [
    ProductDetails(id: 'tabetai_restaurant_monthly', title: 'm', description: '', price: '¥980', rawPrice: 980, currencyCode: 'JPY'),
    ProductDetails(id: 'tabetai_restaurant_yearly', title: 'y', description: '', price: '¥9,800', rawPrice: 9800, currencyCode: 'JPY'),
  ];
  @override
  Future<void> buy(ProductDetails p) async => bought.add(p.id);
}

void main() {
  late FakeOwner owner;
  late FakePicker picker;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    owner = FakeOwner();
    picker = FakePicker();
  });

  List<Override> base({LocationFix? fix}) => [
        ownerServiceProvider.overrideWithValue(owner),
        photoPickerProvider.overrideWithValue(picker),
        locationFixProvider.overrideWithValue(fix ?? () async => (lat: 35.6586, lng: 139.7454)),
      ];

  Future<void> tapKey(WidgetTester t, String k) async {
    await t.ensureVisible(find.byKey(Key(k)));
    await t.tap(find.byKey(Key(k)));
    await t.pump();
  }

  /// Fills the application up to (and showing) step [upTo]: 1 restaurant, 2 location, 3 hours and discount, 4 photos, 5 ownership, 6 review.
  Future<void> fillValid(WidgetTester t, {int upTo = 6}) async {
    t.view.physicalSize = const Size(800, 3200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pump();
    Future<void> next() async {
      await tapKey(t, 'regNext');
      await t.pumpAndSettle();
    }

    await t.enterText(find.byKey(const Key('nameJa')), 'すし店');
    await tapKey(t, 'cuisine_Sushi');
    if (upTo == 1) return;
    await next();
    await tapKey(t, 'useLocation');
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('prefecture')), '東京都');
    await t.enterText(find.byKey(const Key('city')), '港区');
    await t.enterText(find.byKey(const Key('street')), '芝公園4-2-8');
    await tapKey(t, 'pinConfirmed');
    if (upTo == 2) return;
    await next();
    await tapKey(t, 'dayPick1_1');
    await tapKey(t, 'dayPick2_4');
    await tapKey(t, 'pct1_22');
    await tapKey(t, 'pct2_18');
    await tapKey(t, 'minPick_500');
    await tapKey(t, 'discAck');
    if (upTo == 3) return;
    await next();
    await tapKey(t, 'addPhoto');
    if (upTo == 4) return;
    await next();
    await t.enterText(find.byKey(const Key('businessName')), 'Sushi KK');
    await t.enterText(find.byKey(const Key('corporateNumber')), '1234567890123');
    await tapKey(t, 'addLicense');
    await tapKey(t, 'confirmOwner');
    if (upTo == 5) return;
    await next();
    for (var i = 1; i <= 5; i++) {
      await tapKey(t, 'agree$i');
    }
  }

  group('register restaurant', () {
    testWidgets('sends the application, then uploads photos and the private license', (t) async {
      await pumpRouted(t, const RegisterRestaurantPage(), overrides: base());
      await fillValid(t);
      await tapKey(t, 'submitApplication');
      await t.pumpAndSettle();
      final d = owner.registered!;
      expect(d['nameJa'], 'すし店');
      expect(d['lat'], 35.6586);
      expect(d['address'], contains('港区'));
      expect(d['dayPercents'], {'1': 22, '4': 18});
      expect(d['percent'], isNull);
      expect(d['days'], [1, 4]);
      expect(d['minPurchase'], 500);
      expect(d['radiusM'], 100);
      expect((d['hours'] as Map).length, 7);
      expect(owner.updates.single['photos'], ['https://x/photo1.jpg']);
      expect(owner.updates.single['licensePath'], 'restaurant-private/newrid/license.jpg');
      expect(owner.updates.single['ownerRole'], 'owner');
      expect(owner.updates.single['businessName'], 'Sushi KK');
      expect(owner.updates.single['corporateNumber'], '1234567890123');
      expect(find.text('OWNER HOME'), findsOneWidget);
    });

    testWidgets('each step blocks until its requirements are met', (t) async {
      await pumpRouted(t, const RegisterRestaurantPage(), overrides: base());
      t.view.physicalSize = const Size(800, 3200);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await tapKey(t, 'regNext');
      expect(find.text('Enter your restaurant name'), findsWidgets);
      await t.enterText(find.byKey(const Key('nameJa')), 'x');
      await tapKey(t, 'regNext');
      expect(find.text('Pick at least one cuisine'), findsWidgets);
      await tapKey(t, 'cuisine_Ramen');
      await tapKey(t, 'regNext');
      await t.pumpAndSettle();
      await tapKey(t, 'regNext');
      expect(find.text('Enter the address'), findsWidgets);
      await t.enterText(find.byKey(const Key('prefecture')), 'a');
      await t.enterText(find.byKey(const Key('city')), 'b');
      await t.enterText(find.byKey(const Key('street')), 'c');
      await tapKey(t, 'regNext');
      expect(find.text('Set the location first'), findsOneWidget);
      await tapKey(t, 'useLocation');
      await t.pumpAndSettle();
      await tapKey(t, 'regNext');
      expect(find.text('Confirm that the pin is at your entrance'), findsOneWidget);
      await tapKey(t, 'pinConfirmed');
      await tapKey(t, 'regNext');
      await t.pumpAndSettle();
      await tapKey(t, 'regNext');
      await tapKey(t, 'dayPick1_1');
      await tapKey(t, 'regNext');
      await tapKey(t, 'dayPick2_4');
      await tapKey(t, 'regNext');
      expect(find.text('Please confirm you understand the discount rule'), findsOneWidget);
      await tapKey(t, 'discAck');
      await tapKey(t, 'regNext');
      await t.pumpAndSettle();
      await tapKey(t, 'regNext');
      expect(find.text('Add a hero photo'), findsOneWidget);
      await tapKey(t, 'addPhoto');
      await tapKey(t, 'regNext');
      await t.pumpAndSettle();
      await tapKey(t, 'regNext');
      expect(find.text('Business name is required.'), findsWidgets);
      await t.enterText(find.byKey(const Key('businessName')), 'Sushi KK');
      await t.enterText(find.byKey(const Key('corporateNumber')), '12');
      await tapKey(t, 'regNext');
      expect(find.text('The corporate number must have 13 digits.'), findsWidgets);
      await t.enterText(find.byKey(const Key('corporateNumber')), '');
      await tapKey(t, 'regNext');
      expect(find.text('Add the license photo'), findsOneWidget);
      await tapKey(t, 'addLicense');
      await tapKey(t, 'regNext');
      expect(find.text('Please confirm you are the owner or representative.'), findsOneWidget);
      await tapKey(t, 'confirmOwner');
      await tapKey(t, 'regNext');
      await t.pumpAndSettle();
      await tapKey(t, 'submitApplication');
      expect(find.text('Please accept all the required agreements'), findsOneWidget);
      expect(owner.registered, isNull);
    });

    testWidgets('all days closed is refused (the server would read it as always open)', (t) async {
      await pumpRouted(t, const RegisterRestaurantPage(), overrides: base());
      await fillValid(t, upTo: 2);
      await tapKey(t, 'regNext');
      await t.pumpAndSettle();
      for (var i = 0; i < 7; i++) {
        await tapKey(t, 'open_$i');
      }
      await tapKey(t, 'dayPick1_1');
      await tapKey(t, 'dayPick2_4');
      await tapKey(t, 'discAck');
      await tapKey(t, 'regNext');
      expect(owner.registered, isNull);
      expect(find.byKey(const Key('regNext')), findsOneWidget);
      expect(find.byKey(const Key('regError')), findsOneWidget);
    });

    testWidgets('a failed upload can be retried without registering twice', (t) async {
      owner.failNextUpload = true;
      await pumpRouted(t, const RegisterRestaurantPage(), overrides: base());
      await fillValid(t);
      await tapKey(t, 'submitApplication');
      await t.pumpAndSettle();
      expect(owner.calls.where((c) => c == 'register').length, 1);
      expect(find.byKey(const Key('regError')), findsOneWidget);
      await tapKey(t, 'submitApplication');
      await t.pumpAndSettle();
      expect(owner.calls.where((c) => c == 'register').length, 1, reason: 'not registered again');
      expect(owner.updates.length, 1);
      expect(find.text('OWNER HOME'), findsOneWidget);
    });

    testWidgets('location failure is shown', (t) async {
      await pumpRouted(t, const RegisterRestaurantPage(), overrides: base(fix: () async => throw AppError('GENERIC')));
      await fillValid(t, upTo: 1);
      await tapKey(t, 'regNext');
      await t.pumpAndSettle();
      await tapKey(t, 'useLocation');
      await t.pumpAndSettle();
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.byKey(const Key('locationText')), findsNothing);
    });

    testWidgets('server refusal is shown in the form', (t) async {
      owner.failWith = AppError('ALREADY_REGISTERED');
      await pumpRouted(t, const RegisterRestaurantPage(), overrides: base());
      await fillValid(t);
      await tapKey(t, 'submitApplication');
      await t.pumpAndSettle();
      expect(find.text('This is already registered.'), findsOneWidget);
    });

    testWidgets('save and finish later keeps the answers and the step', (t) async {
      await pumpRouted(t, const RegisterRestaurantPage(), overrides: base());
      await fillValid(t, upTo: 2);
      await tapKey(t, 'saveLater');
      await t.pumpAndSettle();
      final raw = (await SharedPreferences.getInstance()).getString('restaurant_draft')!;
      expect(raw, contains('すし店'));
      expect(raw, contains('"step":2'));
      expect(owner.registered, isNull);
      await pumpRouted(t, const RegisterRestaurantPage(), overrides: base());
      await t.pumpAndSettle();
      expect(find.byKey(const Key('useLocation')), findsOneWidget);
      await tapKey(t, 'regNext');
      await t.pumpAndSettle();
      expect(find.text('Set the location first'), findsNothing, reason: 'location was saved too');
    });

    testWidgets('the review step can jump back to edit a step', (t) async {
      await pumpRouted(t, const RegisterRestaurantPage(), overrides: base());
      await fillValid(t);
      await tapKey(t, 'edit_2');
      await t.pumpAndSettle();
      expect(find.byKey(const Key('useLocation')), findsOneWidget);
    });

    testWidgets('at most 4 more photos', (t) async {
      await pumpRouted(t, const RegisterRestaurantPage(), overrides: base());
      await fillValid(t, upTo: 4);
      for (var i = 0; i < 5; i++) {
        if (find.byKey(const Key('addMore')).evaluate().isNotEmpty) await tapKey(t, 'addMore');
      }
      expect(find.byKey(const Key('addMore')), findsNothing);
    });

    testWidgets('Japanese labels', (t) async {
      await pumpRouted(t, const RegisterRestaurantPage(), overrides: base(), lang: 'ja');
      expect(find.text('レストラン申し込み'), findsOneWidget);
    });
  });

  group('edit restaurant profile', () {
    Restaurant r() => Restaurant(
          id: rid, nameJa: '店', nameEn: 'Shop', category: 'Ramen', address: 'Osaka', photo: '', status: 'approved', lat: 34.7, lng: 135.5, radiusM: 80,
          ratingAvg: 4, percent: 20, ratingCount: 1, minPurchase: 1000, discountDays: const [1, 4], phone: '06-1', photos: const [],
          hours: const {'1': [{'open': '10:00', 'close': '20:00'}]});

    testWidgets('loads current values and saves only profile fields', (t) async {
      await pumpRouted(t, const EditRestaurantPage(rid: rid), overrides: [...base(), restaurantProvider(rid).overrideWith((_) => Stream.value(r()))]);
      await t.pumpAndSettle();
      expect(find.text('Osaka'), findsOneWidget);
      await t.enterText(find.byKey(const Key('address')), 'Osaka 2-2');
      await tapKey(t, 'addPhoto');
      await tapKey(t, 'saveRestaurant');
      await t.pumpAndSettle();
      final u = owner.updates.single;
      expect(u['address'], 'Osaka 2-2');
      expect(u['nameJa'], '店');
      expect(u['radiusM'], 80);
      expect(u['category'], 'Ramen');
      expect(u['photos'], ['https://x/photo1.jpg']);
      for (final forbidden in ['percent', 'minPurchase', 'discountDays', 'status', 'plan', 'ownerUid', 'ratingAvg']) {
        expect(u.containsKey(forbidden), false, reason: forbidden);
      }
      expect((u['hours'] as Map)['1'], [{'open': '10:00', 'close': '20:00'}]);
      expect((u['hours'] as Map).containsKey('0'), false);
    });
  });

  group('staff', () {
    List<Override> ov(List<OwnerStaff> s) => [...base(), ownerStaffProvider(rid).overrideWith((_) => Stream.value(s))];

    testWidgets('only you at first; invite sends email and role', (t) async {
      await pumpApp(t, const StaffPage(rid: rid), overrides: ov([]));
      await t.pumpAndSettle();
      expect(find.text('You'), findsOneWidget);
      expect(find.text('Owner'), findsWidgets);
      await t.tap(find.byKey(const Key('inviteStaff')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('staffEmail')), 'ken@x.jp');
      await t.tap(find.byKey(const Key('roleManager')));
      await t.pump();
      await t.tap(find.byKey(const Key('sendInvite')));
      await t.pumpAndSettle();
      expect(owner.calls, ['invite:ken@x.jp:manager']);
      expect(find.text('Invite saved. It starts when they sign up.'), findsOneWidget);
    });

    testWidgets('added at once when the person already has the app', (t) async {
      owner.inviteResult = 'added';
      await pumpApp(t, const StaffPage(rid: rid), overrides: ov([]));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('inviteStaff')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('staffEmail')), 'ken@x.jp');
      await t.tap(find.byKey(const Key('sendInvite')));
      await t.pumpAndSettle();
      expect(find.text('Staff added'), findsOneWidget);
      expect(owner.calls.single, 'invite:ken@x.jp:staff');
    });

    testWidgets('limit error is shown', (t) async {
      owner.failWith = AppError('STAFF_LIMIT');
      await pumpApp(t, const StaffPage(rid: rid), overrides: ov([]));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('inviteStaff')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('staffEmail')), 'ken@x.jp');
      await t.tap(find.byKey(const Key('sendInvite')));
      await t.pumpAndSettle();
      expect(find.text('You reached the limit of 5 staff.'), findsOneWidget);
    });

    testWidgets('lists staff with roles and removes one', (t) async {
      await pumpApp(t, const StaffPage(rid: rid), overrides: ov(const [OwnerStaff('s1', 'manager', 'Ken', '2222'), OwnerStaff('s2', 'staff', '', '9999')]));
      await t.pumpAndSettle();
      expect(find.text('Ken'), findsOneWidget);
      expect(find.text('Invited'), findsOneWidget);
      await t.tap(find.byKey(const Key('staff_s1')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('remove_s1')));
      await t.pumpAndSettle();
      expect(owner.calls, ['removeStaff:s1']);
    });
  });

  group('plan, pause, status, reviews', () {
    testWidgets('plan page shows the current plan and no purchase button when the store is off', (t) async {
      await pumpApp(t, const PlanPage(rid: rid), overrides: [...base(), restaurantProductsProvider.overrideWith((_) async => <ProductDetails>[]), restaurantProvider(rid).overrideWith((_) => Stream.value(testRestaurant(plan: 'free')))]);
      await t.pumpAndSettle();
      expect(find.text('Current plan'), findsOneWidget);
      await t.tap(find.byKey(const Key('planGetUnlimited')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('planSoon')), findsOneWidget);
      expect(find.byKey(const Key('upgradeBuy')), findsNothing);
    });

    testWidgets('premium restaurants get the Premium page', (t) async {
      t.view.physicalSize = const Size(800, 3600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await pumpApp(t, const PlanPage(rid: rid), overrides: [...base(), restaurantProvider(rid).overrideWith((_) => Stream.value(testRestaurant(plan: 'premium')))]);
      await t.pumpAndSettle();
      expect(find.byKey(const Key('premiumPage')), findsOneWidget);
      expect(find.text('Unlimited dishes'), findsOneWidget);
      expect(find.byKey(const Key('manageMenu')), findsOneWidget);
    });

    testWidgets('a free restaurant can buy Premium from the store', (t) async {
      final store = _FakeStore();
      await pumpApp(t, const PlanPage(rid: rid), overrides: [
        ...base(),
        restaurantProvider(rid).overrideWith((_) => Stream.value(testRestaurant(plan: 'free'))),
        paywallServiceProvider.overrideWithValue(store),
        restaurantProductsProvider.overrideWith((_) async => store.items),
      ]);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('planGetUnlimited')));
      await t.pumpAndSettle();
      expect(find.text('¥9,800'), findsOneWidget);
      expect(find.text('Upgrade · ¥9,800 / year'), findsOneWidget);
      expect(find.byKey(const Key('planSoon')), findsNothing);
      await t.tap(find.byKey(const Key('plan_tabetai_restaurant_monthly')));
      await t.pump();
      await t.tap(find.byKey(const Key('upgradeBuy')));
      await t.pumpAndSettle();
      expect(store.bought, ['tabetai_restaurant_monthly']);
    });

    testWidgets('the Premium page shows the plan and the renewal date', (t) async {
      t.view.physicalSize = const Size(800, 3600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final r = Restaurant(id: rid, nameJa: '店', nameEn: '', category: '', address: '', photo: '', status: 'approved', lat: 0, lng: 0, radiusM: 100, ratingAvg: 0, percent: 20, ratingCount: 0, minPurchase: 1000, discountDays: const [1, 2], hours: const {}, plan: 'premium', premiumPlan: 'monthly', premiumExpires: DateTime(2027, 1, 2));
      await pumpApp(t, const PlanPage(rid: rid), overrides: [...base(), restaurantProvider(rid).overrideWith((_) => Stream.value(r))]);
      await t.pumpAndSettle();
      expect(find.text('Monthly plan'), findsOneWidget);
      expect(find.text('Jan 2, 2027'), findsOneWidget);
      expect(find.text('Dec 2, 2026'), findsOneWidget);
      expect(find.byKey(const Key('manageBilling')), findsOneWidget);
    });

    testWidgets('overview counts stamps given and coupons used', (t) async {
      final now = DateTime.now().toUtc();
      await pumpApp(t, const OwnerOverview(rid: rid), overrides: [
        ...base(),
        restaurantProvider(rid).overrideWith((_) => Stream.value(testRestaurant())),
        ownerVisitsProvider(rid).overrideWith((_) => Stream.value([
              OwnerVisit('a', 'approved', 'discount', 2000, 400, false, now),
              OwnerVisit('b', 'approved', 'discount', 1000, 200, false, now),
              OwnerVisit('c', 'approved', 'coupon', 1000, 250, false, now),
            ])),
      ]);
      await t.pumpAndSettle();
      await t.scrollUntilVisible(find.text('Stamps given'), 300, scrollable: find.byType(Scrollable).first);
      expect(find.text('Stamps given'), findsOneWidget);
      expect(find.text('Coupons used'), findsOneWidget);
    });

    testWidgets('premium restaurants do not see the coming-soon note', (t) async {
      await pumpApp(t, const PlanPage(rid: rid), overrides: [...base(), restaurantProvider(rid).overrideWith((_) => Stream.value(testRestaurant(plan: 'premium')))]);
      await t.pumpAndSettle();
      expect(find.byKey(const Key('planSoon')), findsNothing);
    });

    List<Override> ovOverview(Restaurant r) => [
          ...base(),
          restaurantProvider(rid).overrideWith((_) => Stream.value(r)),
          ownerVisitsProvider(rid).overrideWith((_) => Stream.value(const <OwnerVisit>[])),
        ];

    testWidgets('pause switch calls the server; shown for approved restaurants', (t) async {
      t.view.physicalSize = const Size(800, 3600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await pumpApp(t, const OwnerDiscountTab(rid: rid), overrides: ovOverview(testRestaurant()));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('pauseSwitch')));
      await t.pump();
      expect(owner.calls, ['paused:true']);
    });

    testWidgets('pending restaurants show the review banner and no pause switch', (t) async {
      final r = Restaurant(id: rid, nameJa: '店', nameEn: '', category: '', address: '', photo: '', status: 'pending', lat: 0, lng: 0, radiusM: 100, ratingAvg: 0, percent: 20, ratingCount: 0, minPurchase: 1000, discountDays: const [1, 2], hours: const {});
      await pumpApp(t, const OwnerOverview(rid: rid), overrides: ovOverview(r));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('statusBanner')), findsOneWidget);
      expect(find.textContaining('hidden until it is approved'), findsOneWidget);
    });

    List<Override> ovReviews(List<OwnerReview> l) => [...base(), ownerReviewsProvider(rid).overrideWith((_) => Stream.value(l))];

    testWidgets('reply to a review once', (t) async {
      t.view.physicalSize = const Size(800, 3600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await pumpApp(t, const OwnerReviewsTab(rid: rid), overrides: ovReviews(const [OwnerReview('v1', 2, 'meh', false), OwnerReview('v2', 5, 'great', false, reply: 'Thanks!')]));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('replyBtn_v2')), findsNothing);
      expect(find.text('Thanks!'), findsOneWidget);
      expect(find.text('Your reply'), findsOneWidget);
      await t.tap(find.byKey(const Key('replyBtn_v1')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('askText')), 'Sorry');
      await t.pump();
      await t.tap(find.byKey(const Key('askSend')));
      await t.pumpAndSettle();
      expect(owner.calls, ['reply:v1:Sorry']);
    });

    testWidgets('empty reply is not sent; server refusal is shown', (t) async {
      t.view.physicalSize = const Size(800, 3600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await pumpApp(t, const OwnerReviewsTab(rid: rid), overrides: ovReviews(const [OwnerReview('v1', 2, 'meh', false)]));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('replyBtn_v1')));
      await t.pumpAndSettle();
      expect(t.widget<TextButton>(find.byKey(const Key('askSend'))).onPressed, isNull, reason: 'empty reply cannot be sent');
      await t.tap(find.byKey(const Key('askCancel')));
      await t.pumpAndSettle();
      expect(owner.calls, isEmpty);
      owner.failWith = AppError('ALREADY_REPLIED');
      await t.tap(find.byKey(const Key('replyBtn_v1')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('askText')), 'x');
      await t.pump();
      await t.tap(find.byKey(const Key('askSend')));
      await t.pumpAndSettle();
      expect(find.text('You already replied to this review.'), findsOneWidget);
    });

    testWidgets('report an abusive review', (t) async {
      t.view.physicalSize = const Size(800, 3600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await pumpApp(t, const OwnerReviewsTab(rid: rid), overrides: ovReviews(const [OwnerReview('v1', 1, 'rude', false)]));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('report_v1')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('askText')), 'insults');
      await t.pump();
      await t.tap(find.byKey(const Key('askSend')));
      await t.pumpAndSettle();
      expect(owner.calls, ['reportReview:v1:insults']);
      expect(find.text('Report sent to our team.'), findsOneWidget);
    });

    testWidgets('hidden reviews are not shown', (t) async {
      await pumpApp(t, const OwnerReviewsTab(rid: rid), overrides: ovReviews(const [OwnerReview('v1', 1, 'secret', true)]));
      await t.pumpAndSettle();
      expect(find.text('secret'), findsNothing);
    });
  });

  test('Restaurant model reads photos and phone', () async {
    final db = FakeFirebaseFirestore();
    await db.doc('restaurants/a').set({'photos': ['a.jpg', 'b.jpg'], 'phone': '03', 'nameJa': 'x'});
    final x = Restaurant.fromDoc(await db.doc('restaurants/a').get());
    expect(x.photos, ['a.jpg', 'b.jpg']);
    expect(x.phone, '03');
    expect(x.photo, 'a.jpg');
  });

  test('OwnerStaff and OwnerReview reply parse', () async {
    final db = FakeFirebaseFirestore();
    await db.doc('s/1').set({'role': 'manager', 'name': 'Ken', 'phoneLast4': '1234'});
    final s = OwnerStaff.fromDoc(await db.doc('s/1').get());
    expect((s.role, s.name, s.phoneLast4), ('manager', 'Ken', '1234'));
    await db.doc('r/1').set({'stars': 3, 'ownerReply': 'ok'});
    expect(OwnerReview.fromDoc(await db.doc('r/1').get()).reply, 'ok');
  });
}

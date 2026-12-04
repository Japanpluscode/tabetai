import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/errors.dart';
import '../../core/hours.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart' show yen;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';
import 'app_widgets.dart';
import 'owner_discount.dart';
import 'owner_qr_page.dart';
import 'restaurant_form.dart';

typedef PostalLookup = Future<({String prefecture, String city, String street})?> Function(String zip);

/// Looks the 7 digits up at zipcloud (free Japan Post data). Null when nothing is found or there is no network.
Future<({String prefecture, String city, String street})?> zipcloudLookup(String zip) async {
  try {
    final c = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    final req = await c.getUrl(Uri.parse('https://zipcloud.ibsnet.co.jp/api/search?zipcode=$zip'));
    final res = await req.close().timeout(const Duration(seconds: 8));
    final body = await res.transform(utf8.decoder).join();
    c.close();
    final results = (jsonDecode(body) as Map)['results'] as List?;
    if (results == null || results.isEmpty) return null;
    final r = results.first as Map;
    return (prefecture: (r['address1'] ?? '') as String, city: (r['address2'] ?? '') as String, street: (r['address3'] ?? '') as String);
  } catch (_) {
    return null;
  }
}

final postalLookupProvider = Provider<PostalLookup>((_) => zipcloudLookup);

/// Owner application (blueprint 7.1). The restaurant stays hidden until an admin approves it.
/// Step 1 (the account) is created before this page opens; steps 2 to 7 are here.
class RegisterRestaurantPage extends ConsumerStatefulWidget {
  const RegisterRestaurantPage({super.key});
  @override
  ConsumerState<RegisterRestaurantPage> createState() => _RegisterRestaurantPageState();
}

class _RegisterRestaurantPageState extends ConsumerState<RegisterRestaurantPage> {
  final _d = RestaurantDraft();
  bool _busy = false, _tried = false;
  String? _error;
  String? _rid; // set once the server created it, so a retry does not register twice
  int _step = 1;
  bool _confirmOwner = false;
  final _ag = [false, false, false, false, false];
  final _taps = <TapGestureRecognizer>[];
  static const _draftKey = 'restaurant_draft';

  @override
  void dispose() {
    for (final t in _taps) {
      t.dispose();
    }
    _d.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_draftKey);
      if (raw == null || !mounted) return;
      final m = jsonDecode(raw) as Map<String, dynamic>;
      setState(() {
        _d.nameJa.text = (m['nameJa'] ?? '') as String;
        _d.phone.text = (m['phone'] ?? '') as String;
        _d.cuisines = [for (final c in (m['cuisines'] as List? ?? const [])) c as String];
        _d.priceRange = ((m['priceRange'] ?? 2) as num).toInt();
        _d.website.text = (m['website'] ?? '') as String;
        _d.description.text = (m['description'] ?? '') as String;
        _d.postal.text = (m['postal'] ?? '') as String;
        _d.prefecture.text = (m['prefecture'] ?? '') as String;
        _d.city.text = (m['city'] ?? '') as String;
        _d.street.text = (m['street'] ?? '') as String;
        _d.building.text = (m['building'] ?? '') as String;
        _d.station.text = (m['station'] ?? '') as String;
        _d.pinConfirmed = m['pinConfirmed'] == true;
        _d.lat = (m['lat'] as num?)?.toDouble();
        _d.lng = (m['lng'] as num?)?.toDouble();
        _d.radius = ((m['radius'] ?? 50) as num).toDouble().clamp(30, 100);
        if (m['hours'] is Map) _d.hours = hoursFromMap(Map<String, dynamic>.from(m['hours'] as Map));
        _d.d1 = (m['d1'] as num?)?.toInt();
        _d.d2 = (m['d2'] as num?)?.toInt();
        _d.p1 = ((m['p1'] ?? 20) as num).toInt();
        _d.p2 = ((m['p2'] ?? 20) as num).toInt();
        _d.minPurchase = ((m['minPurchase'] ?? 1000) as num).toInt();
        _d.discAck = m['discAck'] == true;
        _d.ownerRole = (m['ownerRole'] ?? 'owner') as String;
        _d.businessName.text = (m['businessName'] ?? '') as String;
        _d.corporateNumber.text = (m['corporateNumber'] ?? '') as String;
        _confirmOwner = m['confirmOwner'] == true;
        _step = ((m['step'] ?? 1) as num).toInt().clamp(0, 6);
      });
    } catch (_) {}
  }

  Future<void> _saveDraftAndLeave() async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          _draftKey,
          jsonEncode({
            'step': _step,
            'nameJa': _d.nameJa.text,
            'phone': _d.phone.text,
            'cuisines': _d.cuisines,
            'priceRange': _d.priceRange,
            'website': _d.website.text,
            'description': _d.description.text,
            'postal': _d.postal.text,
            'prefecture': _d.prefecture.text,
            'city': _d.city.text,
            'street': _d.street.text,
            'building': _d.building.text,
            'station': _d.station.text,
            'pinConfirmed': _d.pinConfirmed,
            'lat': _d.lat,
            'lng': _d.lng,
            'radius': _d.radius,
            'hours': hoursToMap(_d.hours),
            'd1': _d.d1,
            'd2': _d.d2,
            'p1': _d.p1,
            'p2': _d.p2,
            'minPurchase': _d.minPurchase,
            'discAck': _d.discAck,
            'ownerRole': _d.ownerRole,
            'businessName': _d.businessName.text,
            'corporateNumber': _d.corporateNumber.text,
            'confirmOwner': _confirmOwner,
          }));
    } catch (_) {}
    messenger.showSnackBar(SnackBar(content: Text(l.draftSaved)));
    router.canPop() ? router.pop() : router.go('/owner');
  }

  Future<void> _clearDraft() async {
    try {
      await (await SharedPreferences.getInstance()).remove(_draftKey);
    } catch (_) {}
  }

  // Problems of each step. Field problems show under the field once Continue was tapped; the others in the red line.
  String? _nameErr(AppLocalizations l) => _d.nameJa.text.trim().isEmpty ? l.apErrName : null;
  String? _cuisineErr(AppLocalizations l) => _d.cuisines.isEmpty ? l.apErrCuisine : null;
  String? _addrErr(AppLocalizations l) => _d.prefecture.text.trim().isEmpty || _d.city.text.trim().isEmpty || _d.street.text.trim().isEmpty ? l.apErrAddr : null;
  String? _bizErr(AppLocalizations l) => _d.businessName.text.trim().isEmpty ? l.bizNameNeeded : null;
  String? _corpErr(AppLocalizations l) {
    final c = _d.corporateNumber.text.trim();
    return c.isNotEmpty && !RegExp(r'^\d{13}$').hasMatch(c) ? l.corpInvalid : null;
  }

  String? _stepProblem(AppLocalizations l, int step) {
    switch (step) {
      case 1:
        return _nameErr(l) ?? _cuisineErr(l);
      case 2:
        if (_addrErr(l) != null) return _addrErr(l);
        if (_d.lat == null) return l.locationNeeded;
        if (!_d.pinConfirmed) return l.apErrPin;
        return null;
      case 3:
        if (!hasOpenDay(_d.hours)) return l.secHours;
        if (_d.d1 == null || _d.d2 == null) return l.twoDaysNeeded;
        if (!_d.discAck) return l.apErrAck;
        return null;
      case 4:
        return _d.hero == null ? l.apErrHero : null;
      case 5:
        if (_bizErr(l) != null) return _bizErr(l);
        if (_corpErr(l) != null) return _corpErr(l);
        if (_d.license == null) return l.licenseNeeded;
        if (!_confirmOwner) return l.ownershipNeeded;
        return null;
      case 6:
        return _ag.take(4).every((x) => x) ? null : l.apErrAgree;
    }
    return null;
  }

  void _next() {
    final l = AppLocalizations.of(context)!;
    final p = _stepProblem(l, _step);
    setState(() {
      _tried = true;
      _error = p;
    });
    if (p != null) return;
    if (_step < 6) {
      setState(() {
        _step++;
        _tried = false;
      });
    }
  }

  void _back() {
    if (_step <= 1) {
      context.canPop() ? context.pop() : context.go('/owner');
    } else {
      setState(() {
        _step--;
        _tried = false;
        _error = null;
      });
    }
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context)!;
    for (final s in [1, 2, 3, 4, 5, 6]) {
      final p = _stepProblem(l, s);
      if (p != null) {
        setState(() {
          _tried = true;
          _error = p;
          if (s != 6) _step = s;
        });
        return;
      }
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final svc = ref.read(ownerServiceProvider);
    try {
      _rid ??= await svc.registerRestaurant(_d.toRegisterData());
      final urls = <String>[..._d.photoUrls];
      final files = [if (_d.hero != null) _d.hero!, ..._d.more];
      for (final f in files) {
        urls.add(await svc.uploadPhoto(_rid!, f));
      }
      _d.hero = null;
      _d.more = [];
      _d.photoUrls = urls;
      final logoUrl = _d.logo == null ? null : await svc.uploadPhoto(_rid!, _d.logo!);
      final path = await svc.uploadLicense(_rid!, _d.license!);
      await svc.updateRestaurant(_rid!, {'photos': urls, if (logoUrl != null) 'logoUrl': logoUrl, 'licensePath': path, ..._d.toOwnershipUpdate()});
      unawaited(_clearDraft());
      ref.invalidate(ownerRestaurantIdProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.applicationSent)));
      context.go('/owner');
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e is AppError ? e : AppError('GENERIC')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _useLocation() async {
    setState(() => _error = null);
    try {
      final p = await ref.read(locationFixProvider)();
      setState(() {
        _d.lat = p.lat;
        _d.lng = p.lng;
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    }
  }

  Future<void> _postal(String v) async {
    final zip = v.replaceAll(RegExp(r'\D'), '');
    if (zip.length != 7) return;
    final r = await ref.read(postalLookupProvider)(zip);
    if (r == null || !mounted) return;
    setState(() {
      _d.prefecture.text = r.prefecture;
      _d.city.text = r.city;
      if (_d.street.text.trim().isEmpty) _d.street.text = r.street;
    });
  }

  List<(int, String)> _chips(AppLocalizations l) {
    final dp = _d.dayPercents;
    final days = dp.keys.toList()..sort((a, b) => (a == 0 ? 7 : a).compareTo(b == 0 ? 7 : b));
    return [for (final d in days) (dp[d]!, dayNames(l, [d]))];
  }

  Widget _preview(AppLocalizations l) => PagePreview(
        name: _d.nameJa.text.trim().isEmpty ? l.apYourRest : _d.nameJa.text.trim(),
        cuisine: _d.cuisines.isEmpty ? l.apRowCuisine : [for (final c in _d.cuisines) cuisineLabel(context, c)].join(', '),
        price: _d.priceRange,
        chips: _chips(l),
        address: _d.fullAddress.isEmpty ? l.apYourAddr : _d.fullAddress,
        hero: _d.hero,
      );

  Widget _head(AppLocalizations l, int n, String name, String title, String sub) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${l.stepOf(n, 7)} · $name', style: const TextStyle(fontSize: 11, color: T.pink, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: -.6)),
        const SizedBox(height: 4),
        Text(sub, style: const TextStyle(fontSize: 13.5, color: T.rMut, height: 1.35)),
        const SizedBox(height: 14),
      ]);

  Widget _row(String k, String v) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: T.rLine))),
        child: Row(children: [
          Text(k, style: const TextStyle(color: T.rMut, fontSize: 14)),
          const SizedBox(width: 12),
          Expanded(child: Text(v.isEmpty ? '-' : v, textAlign: TextAlign.right, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
        ]),
      );

  Widget _summary(String title, int step, List<(String, String)> rows) => ACard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
            InkWell(key: Key('edit_$step'), onTap: () => setState(() => _step = step), child: Padding(padding: const EdgeInsets.all(4), child: Text(AppLocalizations.of(context)!.editLink, style: const TextStyle(color: T.pink, fontWeight: FontWeight.w900, fontSize: 13.5)))),
          ]),
          const SizedBox(height: 4),
          for (final r in rows) _row(r.$1, r.$2),
        ]),
      );

  List<InlineSpan> _agreeSpans(String s, List<String> routes) {
    final parts = s.split('**');
    var link = 0;
    return [
      for (var i = 0; i < parts.length; i++)
        if (parts[i].isNotEmpty)
          if (i.isOdd)
            TextSpan(
              text: parts[i],
              style: const TextStyle(color: T.pink, fontWeight: FontWeight.w900),
              recognizer: (() {
                final route = routes[link++ % routes.length];
                final r = TapGestureRecognizer()..onTap = () => context.push(route);
                _taps.add(r);
                return r;
              })(),
            )
          else
            TextSpan(text: parts[i]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
    void ch() => setState(() {});
    final user = ref.watch(userProvider).valueOrNull;
    final picker = ref.read(photoPickerProvider);
    final dayOrder = [1, 2, 3, 4, 5, 6, 0];
    final pricesHelp = [l.apPrice1, l.apPrice2, l.apPrice3];

    Widget body;
    switch (_step) {
      case 0:
        body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _head(l, 1, l.apS1, l.apAccTitle, l.apAccSub),
          ACard(child: Column(children: [
            AField(label: l.suName, hint: '', controller: TextEditingController(text: user?.name ?? ''), enabled: false),
            AField(label: l.suEmail, hint: '', controller: TextEditingController(text: user?.email ?? ''), enabled: false),
          ])),
        ]);
      case 1:
        body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _head(l, 2, l.apS2, l.apRestTitle, l.apRestSub),
          ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AField(fieldKey: const Key('nameJa'), label: l.apName, hint: l.apNameHint, controller: _d.nameJa, onChanged: (_) => ch(), error: _tried ? _nameErr(l) : null),
            Padding(padding: const EdgeInsets.only(bottom: 7), child: Text.rich(TextSpan(children: [TextSpan(text: l.apCuisine, style: const TextStyle(fontWeight: FontWeight.w800)), TextSpan(text: ' ${l.apUpTo3}')]), style: const TextStyle(fontSize: 12, color: T.rMut))),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final c in restaurantCategories)
                APill(
                  pillKey: Key('cuisine_$c'),
                  label: cuisineLabel(context, c),
                  selected: _d.cuisines.contains(c),
                  onTap: () => setState(() {
                    if (_d.cuisines.contains(c)) {
                      _d.cuisines.remove(c);
                    } else if (_d.cuisines.length < 3) {
                      _d.cuisines.add(c);
                    }
                  }),
                ),
            ]),
            if (_tried && _cuisineErr(l) != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_cuisineErr(l)!, style: const TextStyle(color: T.error, fontSize: 12, fontWeight: FontWeight.w600))),
            const SizedBox(height: 16),
            Padding(padding: const EdgeInsets.only(bottom: 7), child: Text(l.apPrice, style: const TextStyle(fontSize: 12, color: T.rMut, fontWeight: FontWeight.w800))),
            Row(children: [
              for (var i = 1; i <= 3; i++)
                Expanded(
                  child: InkWell(
                    key: Key('price_$i'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() => _d.priceRange = i),
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: _d.priceRange == i ? T.pink : Colors.transparent, borderRadius: BorderRadius.circular(14)),
                      child: Text('¥' * i, style: TextStyle(fontWeight: FontWeight.w800, color: _d.priceRange == i ? Colors.white : T.rMut)),
                    ),
                  ),
                ),
            ]),
            Padding(padding: const EdgeInsets.fromLTRB(0, 6, 0, 14), child: Text(pricesHelp[_d.priceRange - 1], style: const TextStyle(fontSize: 12.5, color: T.rMut))),
            AField(fieldKey: const Key('shopPhone'), label: l.apShopPhone, hint: '03 1234 5678', controller: _d.phone, keyboardType: TextInputType.phone),
            AField(fieldKey: const Key('website'), label: l.apWeb, note: l.apOptional, hint: l.apWebHint, controller: _d.website, keyboardType: TextInputType.url),
            AField(fieldKey: const Key('description'), label: l.apDesc, note: l.apOptional, hint: l.apDescHint, controller: _d.description, maxLines: 3),
          ])),
        ]);
      case 2:
        body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _head(l, 3, l.apS3, l.apLocTitle, l.apLocSub),
          ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            OutlinedButton.icon(
              key: const Key('useLocation'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50), foregroundColor: T.ink, side: const BorderSide(color: kFieldBorder), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              onPressed: _useLocation,
              icon: const Icon(Icons.gps_fixed_rounded, size: 20),
              label: Text(l.apUseLoc),
            ),
            Padding(padding: const EdgeInsets.only(top: 8, bottom: 6), child: Text(l.apBest, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: T.rMut))),
            Row(children: [
              const Expanded(child: Divider(color: kFieldBorder)),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text(l.apOrFind, style: const TextStyle(fontSize: 12, color: T.rMut, fontWeight: FontWeight.w700))),
              const Expanded(child: Divider(color: kFieldBorder)),
            ]),
            const SizedBox(height: 10),
            AField(fieldKey: const Key('postal'), label: l.apPostal, hint: '150-0043', prefix: '〒', controller: _d.postal, keyboardType: TextInputType.number, onChanged: _postal),
            Transform.translate(offset: const Offset(0, -6), child: Text(l.apPostalHelp, style: const TextStyle(fontSize: 12.5, color: T.rMut))),
          ])),
          ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(l.apAddress, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
            AField(fieldKey: const Key('prefecture'), label: l.apPref, hint: '東京都', controller: _d.prefecture, onChanged: (_) => ch(), error: _tried && _d.prefecture.text.trim().isEmpty ? l.apErrAddr : null),
            AField(fieldKey: const Key('city'), label: l.apCity, hint: '渋谷区', controller: _d.city, onChanged: (_) => ch(), error: _tried && _d.city.text.trim().isEmpty ? l.apErrAddr : null),
            AField(fieldKey: const Key('street'), label: l.apStreet, hint: '道玄坂1-12-1', controller: _d.street, onChanged: (_) => ch(), error: _tried && _d.street.text.trim().isEmpty ? l.apErrAddr : null),
            AField(fieldKey: const Key('building'), label: l.apBuilding, note: l.apOptional, hint: '2F', controller: _d.building),
            AField(fieldKey: const Key('station'), label: l.apStation, note: l.apOptional, hint: '渋谷駅', controller: _d.station),
          ])),
          ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.apConfirmPin, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            const SizedBox(height: 12),
            Container(
              height: 150,
              decoration: BoxDecoration(color: const Color(0xFFECE4E8), borderRadius: BorderRadius.circular(16)),
              alignment: Alignment.center,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.location_on_outlined, size: 26, color: _d.lat == null ? T.rMut : T.pink),
                const SizedBox(height: 8),
                if (_d.lat == null)
                  Text(l.apPinEmpty, style: const TextStyle(color: T.rMut, fontSize: 13))
                else
                  Text('${_d.lat!.toStringAsFixed(5)}, ${_d.lng!.toStringAsFixed(5)}', key: const Key('locationText'), style: const TextStyle(color: T.ink, fontWeight: FontWeight.w800, fontSize: 14)),
              ]),
            ),
            ACheckRow(checkKey: const Key('pinConfirmed'), value: _d.pinConfirmed, onTap: () => setState(() => _d.pinConfirmed = !_d.pinConfirmed), text: TextSpan(text: l.apPinAt)),
          ])),
        ]);
      case 3:
        final names = [for (final d in dayOrder) dayNames(l, [d])];
        Widget timeBox(int d, bool from) {
          final h = _d.hours[d];
          return Expanded(
            child: InkWell(
              key: Key('${from ? 'from' : 'to'}_$d'),
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final t = await showTimePicker(context: context, initialTime: from ? h.from : h.to);
                if (t == null) return;
                from ? h.from = t : h.to = t;
                ch();
              },
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: kFieldBorder)),
                child: Row(children: [
                  Expanded(child: Text(fmtTime(from ? h.from : h.to), style: TextStyle(fontSize: 14.5, color: h.open ? T.ink : T.muted2))),
                  Icon(Icons.schedule, size: 16, color: h.open ? T.rMut : T.muted2),
                ]),
              ),
            ),
          );
        }

        Widget dayRow(int n) {
          final mine = n == 1 ? _d.d1 : _d.d2, other = n == 1 ? _d.d2 : _d.d1;
          final pct = n == 1 ? _d.p1 : _d.p2;
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(l.dc2Day(n), style: const TextStyle(fontSize: 13, color: T.rMut, fontWeight: FontWeight.w700))),
            Row(children: [
              for (final d in dayOrder)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: d == dayOrder.last ? 0 : 6),
                    child: InkWell(
                      key: Key('dayPick${n}_$d'),
                      borderRadius: BorderRadius.circular(10),
                      onTap: (d == other || !_d.hours[d].open) ? null : () => setState(() => n == 1 ? _d.d1 = d : _d.d2 = d),
                      child: Container(
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: mine == d ? T.pink : (d == other ? Colors.transparent : T.bg), borderRadius: BorderRadius.circular(10)),
                        child: Text(dayNames(l, [d]), style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: mine == d ? Colors.white : ((d == other || !_d.hours[d].open) ? T.dotOff : T.rMut))),
                      ),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              for (final p in discountPercents)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: p == discountPercents.last ? 0 : 6),
                    child: InkWell(
                      key: Key('pct${n}_$p'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() => n == 1 ? _d.p1 = p : _d.p2 = p),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: pct == p ? T.pink : T.bg, borderRadius: BorderRadius.circular(14)),
                        child: Text('$p%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: pct == p ? Colors.white : T.rMut)),
                      ),
                    ),
                  ),
                ),
            ]),
          ]);
        }

        body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _head(l, 4, l.apS4, l.apHoursTitle, l.apHoursSub),
          ACard(child: Column(children: [
            Row(children: [
              Expanded(child: Text(l.apOpenHours, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
              InkWell(
                key: const Key('copyMonday'),
                onTap: () => setState(() {
                  final m = _d.hours[1];
                  for (var i = 0; i < 7; i++) {
                    _d.hours[i] = DayHours(open: m.open, from: m.from, to: m.to);
                  }
                }),
                child: Padding(padding: const EdgeInsets.all(4), child: Text(l.apCopyMon, style: const TextStyle(color: T.pink, fontWeight: FontWeight.w900, fontSize: 13))),
              ),
            ]),
            const SizedBox(height: 6),
            for (var k = 0; k < 7; k++)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: T.rLine))),
                child: Row(children: [
                  SizedBox(width: 44, child: Text(names[k], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14))),
                  timeBox(dayOrder[k], true),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(l.apTo, style: const TextStyle(color: T.rMut, fontSize: 13))),
                  timeBox(dayOrder[k], false),
                  const SizedBox(width: 6),
                  Switch(key: Key('open_${dayOrder[k]}'), value: _d.hours[dayOrder[k]].open, activeThumbColor: Colors.white, activeTrackColor: T.pink, onChanged: (v) => setState(() {
                    _d.hours[dayOrder[k]].open = v;
                    if (!v) {
                      if (_d.d1 == dayOrder[k]) _d.d1 = null;
                      if (_d.d2 == dayOrder[k]) _d.d2 = null;
                    }
                  })),
                ]),
              ),
          ])),
          ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.apYourDisc, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            const SizedBox(height: 4),
            Text(l.apDiscSub, style: const TextStyle(fontSize: 13, color: T.rMut, height: 1.35)),
            const SizedBox(height: 4),
            Text(l.discOpenOnly, style: const TextStyle(fontSize: 12.5, color: T.rMut, height: 1.35)),
            const SizedBox(height: 12),
            dayRow(1),
            const SizedBox(height: 14),
            dayRow(2),
            const SizedBox(height: 14),
            Text(l.minPurchaseSetting, style: const TextStyle(fontSize: 13, color: T.rMut, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Row(children: [
              for (final v in const [500, 1000]) ...[
                APill(pillKey: Key('minPick_$v'), label: yen(v), selected: _d.minPurchase == v, onTap: () => setState(() => _d.minPurchase = v)),
                const SizedBox(width: 8),
              ],
            ]),
            const SizedBox(height: 4),
            Text(l.apMinSub, style: const TextStyle(fontSize: 12.5, color: T.rMut, height: 1.35)),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(14)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.event_outlined, size: 15, color: T.pink)),
                const SizedBox(width: 10),
                Expanded(child: Text.rich(boldSpans(l.apDiscInfo, T.pink, T.pink), style: const TextStyle(fontSize: 13.5, height: 1.4))),
              ]),
            ),
            const SizedBox(height: 6),
            ACheckRow(checkKey: const Key('discAck'), value: _d.discAck, onTap: () => setState(() => _d.discAck = !_d.discAck), text: TextSpan(text: l.apDiscAck)),
          ])),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: T.okL, borderRadius: BorderRadius.circular(14)),
            child: Text.rich(boldSpans(l.apFree, T.ok, T.ok), style: const TextStyle(fontSize: 13.5, height: 1.4)),
          ),
        ]);
      case 4:
        Widget plus(Key k, double size, VoidCallback tap) => DashedBox(boxKey: k, width: size, height: size, onTap: tap, radius: 16, child: const Center(child: Icon(Icons.add, color: T.pink, size: 26)));
        body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _head(l, 5, l.apS5, l.apPhotoTitle, l.apPhotoSub),
          ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(l.apHero, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
              Text(l.apRequired, style: const TextStyle(color: T.rMut, fontSize: 12.5)),
            ]),
            const SizedBox(height: 12),
            if (_d.hero != null)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(fit: StackFit.expand, children: [
                  ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(_d.hero!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkL, child: const Icon(Icons.image, color: T.pink)))),
                  Positioned(right: 6, top: 6, child: InkWell(key: const Key('removeHero'), onTap: () => setState(() => _d.hero = null), child: const CircleAvatar(radius: 12, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 15, color: Colors.white)))),
                ]),
              )
            else
              DashedBox(
                boxKey: const Key('addPhoto'),
                height: 172,
                onTap: () async {
                  final f = await picker.pick();
                  if (f != null) setState(() => _d.hero = f);
                },
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.photo_camera_outlined, color: T.rMut, size: 26),
                  const SizedBox(height: 8),
                  Text(l.apAddHero, style: const TextStyle(fontWeight: FontWeight.w900, color: T.rMut, fontSize: 14.5)),
                  const SizedBox(height: 2),
                  Text(l.apHeroHint, style: const TextStyle(color: T.rMut, fontSize: 12.5)),
                ]),
              ),
            const SizedBox(height: 12),
            for (final t in [l.apTip1, l.apTip2, l.apTip3])
              Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [const Icon(Icons.check_rounded, size: 16, color: T.ok), const SizedBox(width: 8), Expanded(child: Text(t, style: const TextStyle(fontSize: 13, color: T.rMut)))])),
          ])),
          ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(l.apLogo, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
              Text(l.apOptionalCap, style: const TextStyle(color: T.rMut, fontSize: 12.5)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              if (_d.logo != null)
                PhotoTile(file: _d.logo!, size: 76, onRemove: () => setState(() => _d.logo = null))
              else
                plus(const Key('addLogo'), 76, () async {
                  final f = await picker.pick();
                  if (f != null) setState(() => _d.logo = f);
                }),
              const SizedBox(width: 14),
              Expanded(child: Text(l.apLogoHint, style: const TextStyle(color: T.rMut, fontSize: 13.5, height: 1.35))),
            ]),
          ])),
          ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(l.apMore, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
              Text(l.apMoreCap, style: const TextStyle(color: T.rMut, fontSize: 12.5)),
            ]),
            const SizedBox(height: 12),
            Wrap(spacing: 10, runSpacing: 10, children: [
              for (final f in _d.more) PhotoTile(file: f, size: 76, onRemove: () => setState(() => _d.more.remove(f))),
              if (_d.more.length < 4)
                plus(const Key('addMore'), 76, () async {
                  final f = await picker.pick();
                  if (f != null) setState(() => _d.more.add(f));
                }),
            ]),
          ])),
          Padding(padding: const EdgeInsets.fromLTRB(4, 4, 0, 10), child: Text(l.apHowSee, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5))),
          _preview(l),
        ]);
      case 5:
        body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _head(l, 6, l.apS6, l.apOwnTitle, l.apOwnSub),
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.verified_user_outlined, color: Colors.white)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.apBadgeTitle, style: const TextStyle(color: T.pink, fontWeight: FontWeight.w900, fontSize: 15.5)),
                Text(l.apBadgeSub, style: const TextStyle(color: T.rMut, fontSize: 13, height: 1.35)),
              ])),
            ]),
          ),
          ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l.apRole, style: const TextStyle(fontSize: 12, color: T.rMut, fontWeight: FontWeight.w800))),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final (v, label) in [('owner', l.roleOwner), ('manager', l.roleManager), ('representative', l.roleRep)])
                APill(pillKey: Key('role_$v'), label: label, selected: _d.ownerRole == v, onTap: () => setState(() => _d.ownerRole = v)),
            ]),
            const SizedBox(height: 16),
            AField(fieldKey: const Key('businessName'), label: l.apBiz, hint: l.apBizHint, controller: _d.businessName, onChanged: (_) => ch(), error: _tried ? _bizErr(l) : null),
            AField(fieldKey: const Key('corporateNumber'), label: l.apCorp, note: l.apOptional, hint: l.apCorpHint, controller: _d.corporateNumber, keyboardType: TextInputType.number, onChanged: (_) => ch(), error: _tried ? _corpErr(l) : null),
            Padding(padding: const EdgeInsets.only(bottom: 7), child: Text(l.apProof, style: const TextStyle(fontSize: 12, color: T.rMut, fontWeight: FontWeight.w800))),
            DashedBox(
              boxKey: const Key('addLicense'),
              onTap: () async {
                final f = await picker.pick();
                if (f != null) setState(() => _d.license = f);
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Icon(_d.license == null ? Icons.photo_camera_outlined : Icons.check_circle, size: 17, color: _d.license == null ? T.pink : T.ok),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_d.license == null ? l.apUpload : l.licenseAdded, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                    if (_d.license == null) Text(l.apUploadSub, style: const TextStyle(color: T.rMut, fontSize: 12.5, height: 1.35)),
                  ])),
                ]),
              ),
            ),
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.apProofNote, style: const TextStyle(color: T.rMut, fontSize: 12.5))),
          ])),
          ACard(child: ACheckRow(checkKey: const Key('confirmOwner'), value: _confirmOwner, onTap: () => setState(() => _confirmOwner = !_confirmOwner), text: TextSpan(text: l.apOwnConfirm))),
        ]);
      default:
        final roleLabel = switch (_d.ownerRole) { 'manager' => l.roleManager, 'representative' => l.roleRep, _ => l.roleOwner };
        body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _head(l, 7, l.apS7, l.apRevTitle, l.apRevSub),
          _summary(l.apAccount, 0, [(l.apRowName, user?.name ?? ''), (l.apRowEmail, user?.email ?? ''), (l.apRowPhone, user?.phone ?? '')]),
          _summary(l.apRestaurant, 1, [
            (l.apRowName, _d.nameJa.text.trim()),
            (l.apRowCuisine, [for (final c in _d.cuisines) cuisineLabel(context, c)].join(', ')),
            (l.apRowPrice, '¥' * _d.priceRange),
            (l.apRowPhone, _d.phone.text.trim()),
          ]),
          _summary(l.apLocation, 2, [(l.apRowAddress, _d.fullAddress), (l.apRowPostal, _d.postal.text.trim()), (l.apRowPin, _d.pinConfirmed && _d.lat != null ? l.apPinOk : l.apPinNo)]),
          _preview(l),
          const SizedBox(height: 12),
          _summary(l.apOwnership, 5, [(l.apRowRole, roleLabel), (l.apRowBiz, _d.businessName.text.trim()), (l.apRowDoc, _d.license == null ? '' : l.apDocAdded)]),
          ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.apAgreements, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            const SizedBox(height: 6),
            for (final (i, text) in [
              (0, TextSpan(text: l.apAg1)),
              (1, TextSpan(children: _agreeSpans(l.apAg2, const ['/terms']))),
              (2, TextSpan(children: _agreeSpans(l.apAg3, const ['/privacy']))),
              (3, TextSpan(children: _agreeSpans(l.apAg4, const ['/partner-agreement']))),
              (4, TextSpan(text: l.apAg5)),
            ])
              ACheckRow(checkKey: Key('agree${i + 1}'), value: _ag[i], onTap: () => setState(() => _ag[i] = !_ag[i]), text: text),
          ])),
        ]);
    }

    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: Column(children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: T.rLine))),
            child: Row(children: [
              InkWell(
                key: const Key('regBack'),
                onTap: _back,
                borderRadius: BorderRadius.circular(12),
                child: Container(width: 42, height: 42, decoration: BoxDecoration(color: T.bg, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.chevron_left_rounded, size: 26)),
              ),
              const SizedBox(width: 14),
              Text(l.apTitle, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 16), children: [
              ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: (_step + 1) / 7, minHeight: 6, color: T.pink, backgroundColor: T.track)),
              const SizedBox(height: 14),
              body,
              if (_error != null) Padding(padding: const EdgeInsets.only(top: 4, bottom: 4), child: Text(_error!, key: const Key('regError'), style: const TextStyle(color: T.error, fontSize: 13, fontWeight: FontWeight.w600))),
            ]),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(16, 10, 16, MediaQuery.of(context).padding.bottom + 6),
            color: Colors.white,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  key: Key(_step < 6 ? 'regNext' : 'submitApplication'),
                  style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 6, shadowColor: const Color(0x66E8197A), textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  onPressed: _busy ? null : (_step < 6 ? _next : _submit),
                  child: _busy ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(_step < 6 ? l.apContinue : l.apSubmit),
                ),
              ),
              TextButton(key: const Key('saveLater'), onPressed: _busy ? null : _saveDraftAndLeave, child: Text(l.draftSave, style: const TextStyle(color: T.rMut, fontWeight: FontWeight.w800, fontSize: 13.5))),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Edit the public profile of an existing restaurant (not the discount: that has its own rule).
class EditRestaurantPage extends ConsumerStatefulWidget {
  final String rid;
  const EditRestaurantPage({super.key, required this.rid});
  @override
  ConsumerState<EditRestaurantPage> createState() => _EditRestaurantPageState();
}

class _EditRestaurantPageState extends ConsumerState<EditRestaurantPage> {
  final _d = RestaurantDraft();
  bool _loaded = false, _busy = false, _tried = false;
  dynamic _hero; // File picked now

  @override
  void dispose() {
    _d.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context)!;
    setState(() => _tried = true);
    if (_d.nameJa.text.trim().isEmpty) return;
    if (!hasOpenDay(_d.hours)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.secHours)));
      return;
    }
    setState(() => _busy = true);
    final svc = ref.read(ownerServiceProvider);
    try {
      final urls = [..._d.photoUrls];
      if (_hero != null) urls.insert(0, await svc.uploadPhoto(widget.rid, _hero));
      for (final f in _d.newPhotos) {
        urls.add(await svc.uploadPhoto(widget.rid, f));
      }
      await svc.updateRestaurant(widget.rid, {..._d.toProfileUpdate(), 'photos': urls});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.profileSaved)));
      context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// "11:00 - 22:00" when every open day has the same hours, otherwise "Custom hours".
  String _hoursText(AppLocalizations l) {
    final open = [for (var i = 0; i < 7; i++) if (_d.hours[i].open) _d.hours[i]];
    if (open.isEmpty) return l.closedDay;
    final first = '${fmtTime(open.first.from)} - ${fmtTime(open.first.to)}';
    return open.every((h) => '${fmtTime(h.from)} - ${fmtTime(h.to)}' == first) ? first : l.pfCustomHours;
  }

  /// Discount days (current and waiting) must stay open.
  Set<int> _lockedDays() {
    final r = ref.read(restaurantProvider(widget.rid)).valueOrNull;
    if (r == null) return {};
    return {...r.discountDays, ...((r.pendingChange?['days'] as List?) ?? const []).map((e) => (e as num).toInt())};
  }

  Future<void> _editHours() => showOwnerSheet<void>(
        context,
        (sc) => StatefulBuilder(
          builder: (sc, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            HoursSection(d: _d, lockedDays: _lockedDays(), onChanged: () {
              set(() {});
              setState(() {});
            }),
            const SizedBox(height: 8),
            SheetButtons(secondary: AppLocalizations.of(sc)!.cancel, onSecondary: () => Navigator.pop(sc), primary: AppLocalizations.of(sc)!.done, primaryKey: const Key('hoursDone'), onPrimary: () => Navigator.pop(sc)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final r = ref.watch(restaurantProvider(widget.rid)).valueOrNull;
    if (r == null) return OwnerPage(title: l.restProfile, child: const Center(child: CircularProgressIndicator()));
    if (!_loaded) {
      _loaded = true;
      _d.load(r);
    }
    final picker = ref.read(photoPickerProvider);
    final heroUrl = _d.photoUrls.isNotEmpty ? _d.photoUrls.first : '';
    void ch() => setState(() {});
    return OwnerPage(
      title: l.restProfile,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        ACard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(l.apHero, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
              if (r.status == 'approved') StatusPill(l.pfVerifiedOwner, fg: T.ok, bg: T.okL),
            ]),
            const SizedBox(height: 12),
            DashedBox(
              boxKey: const Key('addPhoto'),
              height: 172,
              onTap: () async {
                final f = await picker.pick();
                if (f != null) setState(() => _hero = f);
              },
              child: _hero != null
                  ? ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.file(_hero, fit: BoxFit.cover, width: double.infinity, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image, color: T.pink))))
                  : heroUrl.isNotEmpty
                      ? ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.network(heroUrl, fit: BoxFit.cover, width: double.infinity, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image, color: T.pink))))
                      : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Icon(Icons.photo_camera_outlined, color: T.rMut, size: 26),
                          const SizedBox(height: 8),
                          Text(l.apAddHero, style: const TextStyle(fontWeight: FontWeight.w900, color: T.rMut, fontSize: 14.5)),
                          const SizedBox(height: 2),
                          Text(l.apHeroHint, style: const TextStyle(color: T.rMut, fontSize: 12.5)),
                        ]),
            ),
          ]),
        ),
        ACard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AField(fieldKey: const Key('nameJa'), label: l.apName, hint: l.apNameHint, controller: _d.nameJa, onChanged: (_) => ch(), error: _tried && _d.nameJa.text.trim().isEmpty ? l.apErrName : null),
            AField(fieldKey: const Key('nameEn'), label: l.nameEnLabel, hint: '', controller: _d.nameEn),
            Padding(padding: const EdgeInsets.only(bottom: 7), child: Text(l.apCuisine, style: const TextStyle(fontSize: 12, color: T.rMut, fontWeight: FontWeight.w800))),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final c in restaurantCategories)
                APill(
                  pillKey: Key('cuisine_$c'),
                  label: cuisineLabel(context, c),
                  selected: _d.cuisines.isEmpty ? _d.category == c : _d.cuisines.contains(c),
                  onTap: () => setState(() {
                    if (_d.cuisines.isEmpty) _d.cuisines = [_d.category];
                    if (_d.cuisines.contains(c)) {
                      if (_d.cuisines.length > 1) _d.cuisines.remove(c);
                    } else if (_d.cuisines.length < 3) {
                      _d.cuisines.add(c);
                    }
                    _d.category = _d.cuisines.first;
                  }),
                ),
            ]),
            const SizedBox(height: 16),
            AField(fieldKey: const Key('address'), label: l.addressLabel, hint: '', controller: _d.address),
            AField(fieldKey: const Key('shopPhone'), label: l.apShopPhone, hint: '03 1234 5678', controller: _d.phone, keyboardType: TextInputType.phone),
            Padding(padding: const EdgeInsets.only(bottom: 7), child: Text(l.secHours, style: const TextStyle(fontSize: 12, color: T.rMut, fontWeight: FontWeight.w800))),
            InkWell(
              key: const Key('editHours'),
              borderRadius: BorderRadius.circular(14),
              onTap: _editHours,
              child: Container(
                height: 50,
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: kFieldBorder)),
                child: Row(children: [Expanded(child: Text(_hoursText(l), style: const TextStyle(fontSize: 15))), const Icon(Icons.schedule, size: 18, color: T.rMut)]),
              ),
            ),
            AField(fieldKey: const Key('website'), label: l.apWeb, note: l.apOptional, hint: l.apWebHint, controller: _d.website, keyboardType: TextInputType.url),
            AField(fieldKey: const Key('description'), label: l.pfAbout, hint: l.apDescHint, controller: _d.description, maxLines: 3),
          ]),
        ),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            key: const Key('saveRestaurant'),
            style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
            onPressed: _busy ? null : _save,
            child: _busy ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(l.pfSave),
          ),
        ),
        TextButton.icon(
          key: const Key('profileQr'),
          onPressed: () => showQrSheet(context, widget.rid),
          icon: const Icon(Icons.qr_code_2_rounded, color: T.ink),
          label: Text(l.rdQr, style: const TextStyle(color: T.ink, fontWeight: FontWeight.w900, fontSize: 15)),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }
}

String statusBanner(AppLocalizations l, Restaurant r) => switch (r.status) {
      'pending' => l.statusPending,
      'rejected' => l.statusRejected,
      'paused' => l.statusPaused,
      'suspended' => l.statusSuspended,
      _ => '',
    };

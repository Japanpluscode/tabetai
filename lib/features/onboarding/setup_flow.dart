import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../core/cities.dart';
import '../../services/location_service.dart';
import '../../services/notification_service.dart';
import '../../services/providers.dart';
import '../../core/categories.dart';
import '../auth/auth_widgets.dart';

final tasteOptions = [for (final c in cuisines) if (c.en != 'Other') c.en];
String _tasteEmoji(String t) => cuisineOf(t)?.emoji ?? '🍽️';
const _popularCities = ['Tokyo', 'Yokohama', 'Osaka', 'Kyoto'];

/// Steps after the account is created (step 1 of 5): tastes, location, alerts, how it works.
/// (Phone verification is not here: it comes only after payment.)
class SetupFlow extends ConsumerStatefulWidget {
  const SetupFlow({super.key});
  @override
  ConsumerState<SetupFlow> createState() => _SetupFlowState();
}

class _SetupFlowState extends ConsumerState<SetupFlow> {
  static const _total = 6;
  int _step = 0; // 0 tastes, 1 location, 2 alerts, 3 about you (optional), 4..6 how it works
  String _gender = '', _age = '';
  final _tastes = <String>{};
  String? _city;
  String _q = '';
  final _search = TextEditingController();
  final _prefs = {'discount': true, 'coupons': true, 'reminders': true};
  String? _note;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _saveLocal(String k, Object v) async {
    final p = await SharedPreferences.getInstance();
    if (v is List<String>) {
      await p.setStringList(k, v);
    } else if (v is String) {
      await p.setString(k, v);
    }
  }

  void _finish() {
    if (mounted) context.go('/home');
  }

  void _back() {
    if (_step > 0) setState(() => _step--);
  }

  Future<void> _alertsOn() async {
    try {
      await ref.read(repoProvider).updateProfile(notifPrefs: Map<String, dynamic>.from(_prefs));
    } catch (_) {}
    await NotificationService.requestPermission().catchError((_) => false);
    await NotificationService.registerToken().catchError((_) {});
    setState(() => _step = 3);
  }

  Future<void> _gps(AppLocalizations l) async {
    String? found;
    var allowed = false;
    try {
      final r = await LocationService.currentCity();
      found = r.city;
      allowed = r.status == LocStatus.ok;
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _note = allowed && found != null ? null : l.locBody;
      if (found != null) _city = found;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final ja = Localizations.localeOf(context).languageCode == 'ja';
    String tr(String en, String jp) => ja ? jp : en;
    final stepName = [l.stepTastes, l.stepLocation, l.stepAlerts, tr('ABOUT YOU', 'あなたについて'), l.stepHow, l.stepHow, l.stepHow][_step];
    final n = _step >= 4 ? 6 : _step + 2;
    final skippable = _step == 0 || _step >= 3;
    Widget bar() => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            StepBar(
              step: n,
              total: _total,
              showBack: _step > 0,
              onBack: _back,
              trailing: skippable
                  ? InkWell(key: const Key('setupSkip'), onTap: _step == 0 ? () => setState(() => _step = 1) : (_step == 3 ? () => setState(() => _step = 4) : _finish), child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l.skip, style: const TextStyle(fontWeight: FontWeight.w800, color: T.muted, fontSize: 13))))
                  : null,
            ),
            const SizedBox(height: 22),
            StepLabel('${l.stepOf(n, _total)} · $stepName'),
          ]),
        );
    Widget big(String t, String s) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -.8)),
            const SizedBox(height: 10),
            Text(s, style: const TextStyle(color: T.muted, fontSize: 14, height: 1.4)),
          ]),
        );
    Widget bottom(String label, VoidCallback? tap, {String? link, VoidCallback? linkTap}) => Container(
          padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 10),
          decoration: const BoxDecoration(color: T.bg, border: Border(top: BorderSide(color: T.border))),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                key: const Key('setupNext'),
                style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)), elevation: 6, shadowColor: const Color(0x66E8197A), textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                onPressed: tap,
                child: Text(label),
              ),
            ),
            if (link != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const Key('setupLater'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: T.ink, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                  onPressed: linkTap,
                  child: Text(link),
                ),
              ),
            ],
          ]),
        );

    Widget body;
    Widget foot;
    if (_step == 0) {
      body = ListView(children: [
        big(l.tastesTitle, l.tastesSub),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(spacing: 10, runSpacing: 10, children: [
            for (final t in tasteOptions)
              InkWell(
                key: Key('taste_$t'),
                onTap: () => setState(() => _tastes.contains(t) ? _tastes.remove(t) : _tastes.add(t)),
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  decoration: BoxDecoration(
                    color: _tastes.contains(t) ? T.pinkL : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _tastes.contains(t) ? T.pink : Colors.transparent, width: 2),
                    boxShadow: const [BoxShadow(color: Color(0x0F8C3C64), blurRadius: 8, offset: Offset(0, 2))],
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(_tasteEmoji(t), style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Text(t, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: _tastes.contains(t) ? T.pink : T.ink)),
                  ]),
                ),
              ),
          ]),
        ),
      ]);
      foot = bottom(_tastes.isEmpty ? l.next : l.continueN(_tastes.length), () async {
        await _saveLocal('tastes', _tastes.toList());
        setState(() => _step = 1);
      });
    } else if (_step == 1) {
      final q = _q.trim().toLowerCase();
      final List<String> cities;
      if (q.isEmpty) {
        cities = [if (_city != null) _city!, ..._popularCities.where((c) => c != _city)].take(5).toList();
      } else {
        cities = cityOptions.where((c) => c.toLowerCase().contains(q) || (cityPrefecture[c] ?? '').toLowerCase().contains(q)).toList();
      }
      body = ListView(children: [
        big(l.locTitle2, l.locSub),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: InkWell(
            key: const Key('setupGps'),
            borderRadius: BorderRadius.circular(18),
            onTap: () => _gps(l),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Color(0x40E8197A), blurRadius: 14, offset: Offset(0, 4))]),
              child: Row(children: [
                const Icon(Icons.gps_fixed_rounded, color: Colors.white, size: 24),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.locUse, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                  Text(l.locGps, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ]),
              ]),
            ),
          ),
        ),
        if (_note != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Text(_note!, style: const TextStyle(fontSize: 12.5))),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
          child: Text(l.locOr, style: const TextStyle(fontSize: 11, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: .8)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            key: const Key('setupCitySearch'),
            controller: _search,
            onChanged: (v) => setState(() => _q = v),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: l.locSearchEg,
              hintStyle: const TextStyle(color: Color(0xFF9E959B), fontWeight: FontWeight.w400),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
              prefixIcon: const Icon(Icons.search, size: 20, color: T.muted),
              suffixIcon: _q.isEmpty ? null : IconButton(icon: const Icon(Icons.close, size: 18, color: Color(0xFF3F5AA0)), onPressed: () => setState(() {
                    _q = '';
                    _search.clear();
                  })),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: T.pink, width: 1.5)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (cities.isNotEmpty)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            clipBehavior: Clip.antiAlias,
            child: Column(children: [
              for (var i = 0; i < cities.length; i++)
                InkWell(
                  key: Key('setupCity_${cities[i]}'),
                  onTap: () => setState(() => _city = cities[i]),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: T.rLine))),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(cities[i], style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: _city == cities[i] ? T.pink : T.ink)),
                          Text('${cityPrefecture[cities[i]] ?? cities[i]}, Japan', style: const TextStyle(fontSize: 11.5, color: T.muted)),
                        ]),
                      ),
                      if (_city == cities[i]) const Icon(Icons.check_rounded, color: T.pink),
                    ]),
                  ),
                ),
            ]),
          ),
      ]);
      foot = bottom(_city == null ? l.next : l.locContinue(_city!), () async {
        if (_city != null) await _saveLocal('city', _city!);
        setState(() => _step = 2);
      });
    } else if (_step == 2) {
      Widget row(String key, String emoji, String title, String sub, {bool last = false}) => Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: T.rLine))),
            child: Row(children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(12)), alignment: Alignment.center, child: Text(emoji, style: const TextStyle(fontSize: 20))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                  const SizedBox(height: 2),
                  Text(sub, style: const TextStyle(fontSize: 12, color: T.muted, height: 1.3)),
                ]),
              ),
              Switch(key: Key('alert_$key'), value: _prefs[key]!, activeThumbColor: Colors.white, activeTrackColor: T.pink, onChanged: (v) => setState(() => _prefs[key] = v)),
            ]),
          );
      body = ListView(children: [
        big(l.alertsTitle, l.alertsSub),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
          child: Column(children: [
            row('discount', '🏷️', l.stDiscountAlerts, l.alDiscSub),
            row('coupons', '🎟️', l.stCouponRem, l.alCouponSub),
            row('reminders', '⭐', l.alRate, l.alRateSub, last: true),
          ]),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), child: Text(l.alNote, style: const TextStyle(fontSize: 12.5, color: T.muted))),
      ]);
      foot = bottom(l.alertsOn, _alertsOn, link: l.alertsLater, linkTap: () => setState(() => _step = 3));
    } else if (_step == 3) {
      Widget opt(String group, String key, String label, bool on, VoidCallback f) => InkWell(
            key: Key('${group}_$key'),
            onTap: f,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              decoration: BoxDecoration(
                color: on ? T.pinkL : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: on ? T.pink : Colors.transparent, width: 2),
                boxShadow: const [BoxShadow(color: Color(0x0F8C3C64), blurRadius: 8, offset: Offset(0, 2))],
              ),
              child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: on ? T.pink : T.ink)),
            ),
          );
      Widget cap(String t) => Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 10), child: Text(t, style: const TextStyle(fontSize: 11, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: .8)));
      final genders = [('f', tr('Female', '女性')), ('m', tr('Male', '男性')), ('o', tr('Other', 'その他'))];
      final ages = [('u20', tr('Under 20', '20歳未満')), ('20s', tr('20s', '20代')), ('30s', tr('30s', '30代')), ('40s', tr('40s', '40代')), ('50s', tr('50s', '50代')), ('60p', tr('60+', '60歳以上'))];
      body = ListView(children: [
        big(tr('Tell us about you', 'あなたについて教えてください'), tr('Optional. Restaurants only see anonymous totals, like "most of our guests are in their 30s".', '任意です。お店には「30代が多い」のような匿名の集計だけが表示されます。')),
        cap(tr('GENDER', '性別')),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Wrap(spacing: 10, runSpacing: 10, children: [for (final g in genders) opt('gender', g.$1, g.$2, _gender == g.$1, () => setState(() => _gender = _gender == g.$1 ? '' : g.$1))])),
        cap(tr('AGE RANGE', '年代')),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Wrap(spacing: 10, runSpacing: 10, children: [for (final a in ages) opt('age', a.$1, a.$2, _age == a.$1, () => setState(() => _age = _age == a.$1 ? '' : a.$1))])),
      ]);
      foot = bottom(_gender.isEmpty && _age.isEmpty ? l.next : tr('Save and continue', '保存して続ける'), () async {
        if (_gender.isNotEmpty || _age.isNotEmpty) {
          try {
            await ref.read(repoProvider).updateProfile(gender: _gender.isEmpty ? null : _gender, ageRange: _age.isEmpty ? null : _age);
          } catch (_) {}
        }
        setState(() => _step = 4);
      });
    } else {
      final i = _step - 4;
      final slides = [('📱', l.how1, l.how1b), ('🧾', l.how2, l.how2b), ('🎁', l.how3, l.how3b)];
      body = ListView(children: [
        const SizedBox(height: 30),
        Center(
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(gradient: T.headerGradient, borderRadius: BorderRadius.circular(40)),
            alignment: Alignment.center,
            child: Text(slides[i].$1, style: const TextStyle(fontSize: 74)),
          ),
        ),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(slides[i].$2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -.6)),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Text(slides[i].$3, textAlign: TextAlign.center, style: const TextStyle(color: T.muted, fontSize: 14.5, height: 1.45)),
        ),
        const SizedBox(height: 22),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var k = 0; k < 3; k++)
            Container(margin: const EdgeInsets.all(3), width: k == i ? 22 : 8, height: 8, decoration: BoxDecoration(color: k == i ? T.pink : T.dotOff, borderRadius: BorderRadius.circular(8))),
        ]),
      ]);
      foot = bottom(i == 2 ? l.getStarted : l.next, () {
        if (i == 2) {
          final name = (ref.read(userProvider).valueOrNull?.name ?? '').split(' ').first;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: T.ink,
            elevation: 0,
            margin: const EdgeInsets.fromLTRB(56, 0, 56, 96),
            shape: const StadiumBorder(),
            content: Text(l.welcomeToast(name), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
          ));
          _finish();
        } else {
          setState(() => _step++);
        }
      });
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: T.bg,
        body: SafeArea(child: Column(children: [bar(), Expanded(child: body), foot])),
      ),
    );
  }
}

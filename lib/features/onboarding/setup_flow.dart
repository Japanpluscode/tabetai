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

const tasteOptions = ['Ramen', 'Sushi', 'Yakiniku', 'Tempura', 'Wagyu', 'Izakaya', 'Soba & Udon', 'Tonkatsu', 'Okonomiyaki', 'Cafe', 'Dessert'];

/// Steps after the account is created: tastes, location, alerts, how it works. Every step can be skipped.
/// (Phone verification is not here: it comes only after payment.)
class SetupFlow extends ConsumerStatefulWidget {
  const SetupFlow({super.key});
  @override
  ConsumerState<SetupFlow> createState() => _SetupFlowState();
}

class _SetupFlowState extends ConsumerState<SetupFlow> {
  int _step = 0; // 0 tastes, 1 location, 2 alerts, 3..5 how it works
  final _tastes = <String>{};
  String? _city;
  String _q = '';
  final _prefs = {'visits': true, 'coupons': true, 'reminders': true};
  String? _note;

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

  Future<void> _alertsOn() async {
    try {
      await ref.read(repoProvider).updateProfile(notifPrefs: Map<String, dynamic>.from(_prefs));
    } catch (_) {}
    await NotificationService.requestPermission().catchError((_) => false);
    await NotificationService.registerToken().catchError((_) {});
    setState(() => _step = 3);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final stepName = [l.stepTastes, l.stepLocation, l.stepAlerts, l.stepHow, l.stepHow, l.stepHow][_step];
    final n = _step > 3 ? 4 : _step + 1;
    Widget bar() => Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: Container(
                    height: 4,
                    margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                    decoration: BoxDecoration(color: i < n ? T.pink : T.dotOff, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: Text('${l.stepOf(n, 4)} · $stepName', style: const TextStyle(fontSize: 11, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1))),
              if (_step < 3)
                TextButton(onPressed: () => setState(() => _step++), style: TextButton.styleFrom(foregroundColor: T.muted), child: Text(l.skip)),
            ]),
          ]),
        );
    Widget big(String t, String s) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.6)),
            const SizedBox(height: 6),
            Text(s, style: const TextStyle(color: T.muted, fontSize: 14)),
          ]),
        );
    Widget bottom(String label, VoidCallback? tap, {String? link, VoidCallback? linkTap}) => Container(
          padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 10),
          decoration: const BoxDecoration(color: T.bg, border: Border(top: BorderSide(color: T.border))),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ElevatedButton(key: const Key('setupNext'), onPressed: tap, child: Text(label)),
            if (link != null) TextButton(onPressed: linkTap, child: Text(link)),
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
                onTap: () => setState(() => _tastes.contains(t) ? _tastes.remove(t) : _tastes.add(t)),
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: _tastes.contains(t) ? T.pinkL : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: _tastes.contains(t) ? T.pink : T.border, width: 1.5),
                  ),
                  child: Text(t, style: TextStyle(fontWeight: FontWeight.w700, color: _tastes.contains(t) ? T.pink : T.ink)),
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
      final cities = cityOptions.where((c) => _q.isEmpty || c.toLowerCase().contains(_q.toLowerCase())).toList();
      body = ListView(children: [
        big(l.locTitle2, l.locSub),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: InkWell(
            onTap: () async {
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
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [T.pink, T.pinkLight]),
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [BoxShadow(color: Color(0x52E8197A), blurRadius: 14, offset: Offset(0, 4))],
              ),
              child: Row(children: [
                const Icon(Icons.my_location, color: Colors.white),
                const SizedBox(width: 12),
                Text(l.locUse, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
              ]),
            ),
          ),
        ),
        if (_note != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Text(_note!, style: const TextStyle(fontSize: 12.5))),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: TextField(onChanged: (v) => setState(() => _q = v), decoration: InputDecoration(hintText: l.locSearch, prefixIcon: const Icon(Icons.search, size: 20))),
        ),
        for (final c in cities)
          InkWell(
            onTap: () => setState(() => _city = c),
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: _city == c ? Border.all(color: T.pink, width: 1.5) : null),
              child: Row(children: [
                Expanded(child: Text(c, style: const TextStyle(fontWeight: FontWeight.w700))),
                if (_city == c) const Icon(Icons.check_rounded, color: T.pink),
              ]),
            ),
          ),
      ]);
      foot = bottom(_city == null ? l.next : l.locContinue(_city!), () async {
        if (_city != null) await _saveLocal('city', _city!);
        setState(() => _step = 2);
      });
    } else if (_step == 2) {
      Widget sw(String key, String label) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(children: [
              Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
              Switch(value: _prefs[key]!, activeThumbColor: Colors.white, activeTrackColor: T.pink, onChanged: (v) => setState(() => _prefs[key] = v)),
            ]),
          );
      body = ListView(children: [
        big(l.alertsTitle, l.alertsSub),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
          child: Column(children: [sw('visits', l.receipts), sw('coupons', '${l.coupons} / ${l.stampsTitle}'), sw('reminders', l.rate)]),
        ),
      ]);
      foot = bottom(l.alertsOn, _alertsOn, link: l.alertsLater, linkTap: () => setState(() => _step = 3));
    } else {
      final i = _step - 3;
      final slides = [(Icons.qr_code_scanner_rounded, l.how1, l.how1b), (Icons.receipt_long_rounded, l.how2, l.how2b), (Icons.local_activity_rounded, l.how3, l.how3b)];
      body = Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(36)),
          child: Icon(slides[i].$1, size: 64, color: T.pink),
        ),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(slides[i].$2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.6)),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(slides[i].$3, textAlign: TextAlign.center, style: const TextStyle(color: T.muted, fontSize: 15, height: 1.4)),
        ),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var k = 0; k < 3; k++)
            Container(margin: const EdgeInsets.all(4), width: k == i ? 22 : 8, height: 8, decoration: BoxDecoration(color: k == i ? T.pink : T.dotOff, borderRadius: BorderRadius.circular(8))),
        ]),
      ]);
      foot = bottom(i == 2 ? l.getStarted : l.next, () {
        if (i == 2) {
          final name = (ref.read(userProvider).valueOrNull?.name ?? '').split(' ').first;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.welcomeToast(name))));
          _finish();
        } else {
          setState(() => _step++);
        }
      }, link: i < 2 ? l.skip : null, linkTap: _finish);
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 0) setState(() => _step--);
      },
      child: Scaffold(
        backgroundColor: T.bg,
        body: SafeArea(child: Column(children: [bar(), Expanded(child: body), foot])),
      ),
    );
  }
}

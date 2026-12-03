import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/cities.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../services/local_prefs.dart';
import '../../services/location_service.dart';

/// Change the city: use the phone location, or search / type a city.
class LocationPage extends ConsumerStatefulWidget {
  const LocationPage({super.key});
  @override
  ConsumerState<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends ConsumerState<LocationPage> {
  String _q = '';
  bool _busy = false;
  String? _note;
  LocStatus? _status;

  Future<void> _choose(String c) async {
    await ref.read(cityProvider.notifier).set(c);
    if (mounted) context.canPop() ? context.pop() : context.go('/home');
  }

  Future<void> _detect() async {
    final l = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _note = null;
    });
    try {
      final r = await LocationService.currentCity();
      _status = r.status;
      if (r.city != null) {
        await _choose(r.city!);
        return;
      }
      _note = l.locBody;
    } catch (_) {
      _note = l.errGeneric;
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final city = ref.watch(cityProvider);
    final q = _q.trim();
    final cities = cityOptions.where((c) => q.isEmpty || c.toLowerCase().contains(q.toLowerCase())).toList();
    final typed = q.isNotEmpty && !cityOptions.any((c) => c.toLowerCase() == q.toLowerCase());
    Widget row(String c, {bool typedRow = false}) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            key: Key(typedRow ? 'useTyped' : 'city_$c'),
            borderRadius: BorderRadius.circular(14),
            onTap: () => _choose(c),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: city == c ? Border.all(color: T.pink, width: 1.5) : null),
              child: Row(children: [
                Expanded(child: Text(typedRow ? l.locContinue(c) : c, style: const TextStyle(fontWeight: FontWeight.w700))),
                if (city == c) const Icon(Icons.check_rounded, color: T.pink),
              ]),
            ),
          ),
        );
    return PageScaffold(
      title: l.myLocation,
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), children: [
        if (city != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(city, style: const TextStyle(fontSize: 13, color: T.muted, fontWeight: FontWeight.w700))),
        InkWell(
          key: const Key('useCurrentCity'),
          borderRadius: BorderRadius.circular(18),
          onTap: _busy ? null : _detect,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [T.pink, T.pinkLight]), borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white)) : const Icon(Icons.my_location, color: Colors.white),
              const SizedBox(width: 12),
              Text(l.locUse, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
            ]),
          ),
        ),
        if (_note != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_note!, style: const TextStyle(fontSize: 12.5)),
                if (_status == LocStatus.deniedForever || _status == LocStatus.serviceOff)
                  TextButton(
                    onPressed: () => _status == LocStatus.serviceOff ? LocationService.openLocationSettings() : LocationService.openAppSettings(),
                    child: Text(l.openSettings),
                  ),
              ]),
            ),
          ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('citySearch'),
          decoration: InputDecoration(hintText: l.locSearch, prefixIcon: const Icon(Icons.search)),
          onChanged: (v) => setState(() => _q = v),
        ),
        const SizedBox(height: 12),
        if (typed) row(q, typedRow: true),
        for (final c in cities) row(c),
      ]),
    );
  }
}

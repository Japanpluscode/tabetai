import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../services/local_prefs.dart';
import '../onboarding/setup_flow.dart' show cityOptions;

class LocationPage extends ConsumerStatefulWidget {
  const LocationPage({super.key});
  @override
  ConsumerState<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends ConsumerState<LocationPage> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final city = ref.watch(cityProvider);
    final cities = cityOptions.where((c) => _q.isEmpty || c.toLowerCase().contains(_q.toLowerCase())).toList();
    return PageScaffold(
      title: l.myLocation,
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), children: [
        TextField(
          decoration: InputDecoration(hintText: l.locSearch, prefixIcon: const Icon(Icons.search)),
          onChanged: (v) => setState(() => _q = v),
        ),
        const SizedBox(height: 12),
        for (final c in cities)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () async {
                await ref.read(cityProvider.notifier).set(c);
                if (context.mounted) context.pop();
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: city == c ? Border.all(color: T.pink, width: 1.5) : null),
                child: Row(children: [
                  Expanded(child: Text(c, style: const TextStyle(fontWeight: FontWeight.w700))),
                  if (city == c) const Icon(Icons.check_rounded, color: T.pink),
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}

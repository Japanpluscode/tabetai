import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';
import '../home/drawer.dart';

/// Back returns to the side menu when opened from it, otherwise to the previous page.
class BadgesPage extends ConsumerWidget {
  final bool fromMenu;
  const BadgesPage({super.key, this.fromMenu = false});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final visits = ref.watch(visitsProvider).valueOrNull ?? const <Visit>[];
    final ok = visits.where((v) => v.status != 'cancelled').toList();
    final now = DateTime.now().toUtc().add(const Duration(hours: 9));
    final month = ok.where((v) => v.createdAt.toUtc().add(const Duration(hours: 9)).month == now.month && v.createdAt.year == now.year);
    final saved = ok.fold<int>(0, (a, v) => a + v.discountAmount);
    final savedMonth = month.fold<int>(0, (a, v) => a + v.discountAmount);
    // Simple badge thresholds by number of visits. Server may later own this list.
    final badges = <(String, int)>[('1', 1), ('5', 5), ('10', 10), ('25', 25), ('50', 50), ('100', 100)];
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => backOrMenu(context, fromMenu)), title: Text(l.badgesTitle)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          Expanded(child: AppCard(child: Column(children: [Text(yen(savedMonth), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: T.orange)), Text(l.savedThisMonth, style: const TextStyle(fontSize: 12, color: T.mute))]))),
          const SizedBox(width: 8),
          Expanded(child: AppCard(child: Column(children: [Text(yen(saved), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: T.orange)), Text(l.savedTotal, style: const TextStyle(fontSize: 12, color: T.mute))]))),
        ]),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            for (final b in badges)
              Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.emoji_events, size: 40, color: ok.length >= b.$2 ? Colors.amber : T.mute.withOpacity(.4)),
                  const SizedBox(height: 4),
                  Text(b.$2.toString(), style: TextStyle(fontWeight: FontWeight.w900, color: ok.length >= b.$2 ? T.ink : T.mute)),
                  Text(l.visits, style: const TextStyle(fontSize: 11, color: T.mute)),
                ]),
              ),
          ],
        ),
      ]),
    );
  }
}

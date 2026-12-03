import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/badges.dart';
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
    final saved = visits.where((v) => v.status != 'cancelled').fold<int>(0, (a, v) => a + v.discountAmount);
    final ci = currentBadgeIndex(saved);
    final cur = badgeDefs[ci];
    final next = ci + 1 < badgeDefs.length ? badgeDefs[ci + 1] : null;
    return Scaffold(
      backgroundColor: T.bg,
      body: ListView(padding: EdgeInsets.zero, children: [
        Container(
          decoration: const BoxDecoration(gradient: T.headerGradient),
          child: SafeArea(
            bottom: false,
            child: Column(children: [
              PageHeader(title: '', onBack: () => backOrMenu(context, fromMenu)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Row(children: [
                  BadgeMedal(cur, size: 84),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l.bdgCurrent, style: const TextStyle(fontSize: 11, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                      Text(cur.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -.5)),
                      Text(l.bdgSaved(yen(saved)), style: const TextStyle(fontSize: 13, color: T.muted)),
                    ]),
                  ),
                ]),
              ),
              if (next != null)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .6), borderRadius: BorderRadius.circular(18)),
                  child: Column(children: [
                    Row(children: [
                      Expanded(child: Text(l.bdgNext, style: const TextStyle(fontSize: 11, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1))),
                      Text(l.bdgToGo(yen(next.threshold - saved)), style: const TextStyle(fontSize: 12, color: T.pink, fontWeight: FontWeight.w800)),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      BadgeMedal(next, size: 34, locked: true),
                      const SizedBox(width: 10),
                      Text(next.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: ((saved - cur.threshold) / (next.threshold - cur.threshold)).clamp(0.0, 1.0),
                        minHeight: 6,
                        color: T.pink,
                        backgroundColor: T.pinkM.withValues(alpha: .5),
                      ),
                    ),
                  ]),
                ),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
          child: Text(l.bdgAll, style: const TextStyle(fontSize: 12, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1)),
        ),
        for (var i = 0; i < badgeDefs.length; i++)
          Opacity(
            opacity: i > ci ? .55 : 1,
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: i == ci ? Border.all(color: T.pink.withValues(alpha: .5)) : null,
              ),
              child: Row(children: [
                BadgeMedal(badgeDefs[i], size: 52, locked: i > ci),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Flexible(child: Text(badgeDefs[i].name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                      if (i == ci) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(8)),
                          child: Text(l.bdgTag, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ]),
                    Text(badgeDefs[i].desc, style: const TextStyle(color: T.muted, fontSize: 12)),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(yen(badgeDefs[i].threshold), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: i <= ci ? T.pink : T.muted)),
                  Text(i <= ci ? '✓ ${l.bdgEarned}' : l.bdgLocked,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: i <= ci ? T.green : T.muted2)),
                ]),
              ]),
            ),
          ),
        const SizedBox(height: 16),
      ]),
    );
  }
}

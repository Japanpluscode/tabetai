import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/jst.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../services/providers.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final list = ref.watch(notificationsProvider);
    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: Column(children: [
          PageHeader(
            title: l.notifications,
            sub: l.notifSub,
            onBack: () => context.canPop() ? context.pop() : context.go('/home'),
            trailing: InkWell(
              onTap: () => ref.read(repoProvider).markAllRead(),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(l.markAllRead, style: const TextStyle(color: T.pink, fontWeight: FontWeight.w800, fontSize: 12)),
              ),
            ),
          ),
          Expanded(
            child: list.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(notificationsProvider)),
              data: (items) => items.isEmpty
                  ? EmptyState(icon: Icons.notifications_none, text: l.noNotifications)
                  : ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
                      for (final n in items)
                        Dismissible(
                          key: ValueKey(n.id),
                          onDismissed: (_) => ref.read(repoProvider).deleteNotification(n.id),
                          background: Container(color: T.error),
                          child: InkWell(
                            onTap: () {
                              if (n.link.startsWith('/')) context.push(n.link);
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: n.read ? T.border : T.pinkM)),
                              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(color: _bg(n.type), borderRadius: BorderRadius.circular(14)),
                                  child: Icon(_icon(n.type), color: _fg(n.type)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(n.title, style: TextStyle(fontWeight: n.read ? FontWeight.w600 : FontWeight.w800, fontSize: 14)),
                                    const SizedBox(height: 2),
                                    Text(n.body, style: const TextStyle(color: T.muted, fontSize: 12.5, height: 1.35)),
                                    const SizedBox(height: 6),
                                    Text(_when(context, n.createdAt), style: const TextStyle(color: T.muted2, fontSize: 11)),
                                  ]),
                                ),
                                if (!n.read)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    margin: const EdgeInsets.only(top: 18, left: 8),
                                    decoration: const BoxDecoration(color: T.pink, shape: BoxShape.circle),
                                  ),
                              ]),
                            ),
                          ),
                        ),
                    ]),
            ),
          ),
        ]),
      ),
    );
  }

  static String _when(BuildContext context, DateTime d) {
    final l = AppLocalizations.of(context)!;
    final now = jstNow();
    final j = d.toUtc().add(const Duration(hours: 9));
    if (j.year == now.year && j.month == now.month && j.day == now.day) return l.rdToday;
    return DateFormat('MMM d', Localizations.localeOf(context).languageCode).format(j);
  }

  static IconData _icon(String t) => switch (t) {
        'rate' => Icons.star_rounded,
        'coupon' => Icons.confirmation_number_outlined,
        'discount' => Icons.percent_rounded,
        _ => Icons.notifications_none,
      };
  static Color _bg(String t) => switch (t) {
        'rate' => const Color(0xFFFFF3DC),
        'coupon' => const Color(0xFFE4F6EC),
        _ => T.pinkL,
      };
  static Color _fg(String t) => switch (t) {
        'rate' => T.gold,
        'coupon' => T.green,
        _ => T.pink,
      };
}

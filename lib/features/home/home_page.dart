import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';
import '../restaurants/restaurant_card.dart';
import 'home_page_stamps.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final user = ref.watch(userProvider).valueOrNull;
    final rests = ref.watch(restaurantsProvider);
    final notifs = ref.watch(notificationsProvider).valueOrNull ?? const <AppNotification>[];
    final unread = notifs.any((n) => !n.read);
    return Scaffold(
      appBar: AppBar(
        leading: Builder(builder: (c) => IconButton(icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(c).openDrawer())),
        title: Text(l.greeting(user?.name ?? '')),
        actions: [
          IconButton(
            onPressed: () => context.push('/notifications'),
            icon: Stack(children: [
              const Icon(Icons.notifications_none),
              if (unread) const Positioned(right: 0, top: 0, child: CircleAvatar(radius: 4, backgroundColor: T.orange)),
            ]),
          ),
        ],
      ),
      body: rests.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorRetry(message: errorText(context, AppError('NETWORK')), retry: l.retry, onRetry: () => ref.invalidate(restaurantsProvider)),
        data: (list) {
          if (list.isEmpty) return EmptyState(icon: Icons.restaurant, text: l.noRestaurants);
          final now = jstNow();
          final today = list.where((r) => r.isDiscountDay(now)).toList()..sort((a, b) => b.percent.compareTo(a.percent));
          return ListView(padding: const EdgeInsets.all(16), children: [
            const StampStrip(),
            if (today.isNotEmpty) ...[
              Text(l.todaysDiscounts, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              const SizedBox(height: 8),
              for (final r in today.take(5)) RestaurantCard(r: r, lang: lang),
            ],
            AppCard(
              onTap: () => context.push('/nearby'),
              child: Row(children: [
                const Icon(Icons.near_me, color: T.orange),
                const SizedBox(width: 12),
                Expanded(child: Text(l.nearYou, style: const TextStyle(fontWeight: FontWeight.w700))),
                const Icon(Icons.chevron_right),
              ]),
            ),
            Text(l.tabRestaurants, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 8),
            for (final r in list.take(20)) RestaurantCard(r: r, lang: lang),
          ]);
        },
      ),
    );
  }
}

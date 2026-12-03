import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../services/providers.dart';

class StampsPage extends ConsumerWidget {
  const StampsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final cards = ref.watch(stampsProvider);
    final now = DateTime.now().toUtc().add(const Duration(hours: 9));
    final daysLeft = DateTime(now.year, now.month + 1, 0).day - now.day;
    return Scaffold(
      appBar: AppBar(title: Text(l.stampsTitle)),
      body: cards.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(stampsProvider)),
        data: (list) => list.isEmpty
            ? EmptyState(icon: Icons.local_activity, text: l.noStamps, action: l.findRestaurant, onAction: () => context.go('/restaurants'))
            : ListView(padding: const EdgeInsets.all(16), children: [
                for (final c in list)
                  AppCard(
                    onTap: () => context.push('/restaurant/${c.rid}'),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(c.restaurantName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 10),
                      Row(children: [
                        for (var i = 0; i < K.stampsForCoupon; i++)
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              height: 52,
                              decoration: BoxDecoration(color: i < c.count ? T.orange : T.bg, borderRadius: BorderRadius.circular(14)),
                              child: Icon(i < c.count ? Icons.check_rounded : Icons.restaurant, color: i < c.count ? Colors.white : T.mute),
                            ),
                          ),
                      ]),
                      const SizedBox(height: 8),
                      Text(l.stampsLeft(daysLeft), style: const TextStyle(color: T.mute, fontSize: 12)),
                    ]),
                  ),
              ]),
      ),
    );
  }
}

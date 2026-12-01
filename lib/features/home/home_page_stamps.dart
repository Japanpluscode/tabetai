import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../services/providers.dart';

/// Small stamp progress strip on Home: top 2 restaurants this month.
class StampStrip extends ConsumerWidget {
  const StampStrip({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(stampsProvider).valueOrNull ?? const [];
    if (cards.isEmpty) return const SizedBox.shrink();
    final top = [...cards]..sort((a, b) => b.count.compareTo(a.count));
    return AppCard(
      onTap: () => context.go('/stamps'),
      child: Column(children: [
        for (final c in top.take(2))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Expanded(child: Text(c.restaurantName, style: const TextStyle(fontWeight: FontWeight.w700))),
              for (var i = 0; i < K.stampsForCoupon; i++)
                Icon(i < c.count ? Icons.circle : Icons.circle_outlined, size: 16, color: T.orange),
            ]),
          ),
      ]),
    );
  }
}

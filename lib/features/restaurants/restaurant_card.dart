import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../core/errors.dart';

DateTime jstNow() => DateTime.now().toUtc().add(const Duration(hours: 9));

class RestaurantCard extends StatelessWidget {
  final Restaurant r;
  final String lang;
  final double? distanceM;
  const RestaurantCard({super.key, required this.r, required this.lang, this.distanceM});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final today = r.isDiscountDay(jstNow());
    return AppCard(
      onTap: () => context.push('/restaurant/${r.id}'),
      padding: EdgeInsets.zero,
      child: Row(children: [
        ClipRRect(
          borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
          child: SizedBox(
            width: 96,
            height: 96,
            child: r.photo.isEmpty
                ? Container(color: T.orange.withOpacity(.1), child: const Icon(Icons.restaurant, color: T.orange))
                : Image.network(r.photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.orange.withOpacity(.1))),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.name(lang), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              Text(r.category, style: const TextStyle(color: T.mute, fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 4, children: [
                Pill(l.discountPercent(r.percentNow()), color: today ? T.green : T.orange),
                Pill(dayNames(l, r.discountDays), color: T.mute),
                Pill(l.minPurchase(yen(r.minPurchase)), color: T.mute),
              ]),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                Text(' ${r.ratingAvg.toStringAsFixed(1)} (${r.ratingCount})', style: const TextStyle(fontSize: 12)),
                if (distanceM != null) Text('  ·  ${(distanceM! / 1000).toStringAsFixed(1)} km', style: const TextStyle(fontSize: 12, color: T.mute)),
              ]),
            ]),
          ),
        ),
        const SizedBox(width: 8),
      ]),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/jst.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../core/errors.dart' show dayNames;

/// Days grouped by percent, e.g. [([1, 4], 20), ([6], 15)] -> "Mon Thu 20%" and "Sat 15%".
List<(List<int>, int)> discountGroups(Restaurant r) {
  final by = <int, List<int>>{};
  for (final d in (r.discountDays.toList()..sort())) {
    by.putIfAbsent(r.percentOn(d), () => []).add(d);
  }
  final out = [for (final e in by.entries) (e.value, e.key)];
  out.sort((a, b) => b.$2.compareTo(a.$2));
  return out;
}

/// One pill per discount (days + percent), so a restaurant with two deals shows both.
class DiscountChips extends StatelessWidget {
  final Restaurant r;
  final double fontSize;
  const DiscountChips(this.r, {super.key, this.fontSize = 10.5});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final today = jstNow().weekday % 7;
    return Wrap(spacing: 5, runSpacing: 4, children: [
      for (final (days, pct) in discountGroups(r))
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
              color: days.contains(today) ? T.pink : T.pinkDim,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: days.contains(today) ? T.pink : T.pinkM)),
          child: Text.rich(TextSpan(style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, color: days.contains(today) ? Colors.white : T.pink), children: [
            TextSpan(text: '${[for (final d in days) dayNames(l, [d])].join(' ')} '),
            TextSpan(text: '$pct%', style: const TextStyle(fontWeight: FontWeight.w900)),
          ])),
        ),
    ]);
  }
}

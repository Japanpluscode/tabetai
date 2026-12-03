import '../l10n/app_localizations.dart';

String menuCategoryLabel(AppLocalizations l, String c) => switch (c) {
      'starter' => l.menuStarter,
      'dessert' => l.menuDessert,
      'drinks' => l.menuDrinks,
      _ => l.menuMain,
    };

String ratingTagLabel(AppLocalizations l, String t) => switch (t) {
      'great_food' => l.tagGreatFood,
      'good_value' => l.tagGoodValue,
      'friendly_staff' => l.tagFriendlyStaff,
      'fast_service' => l.tagFastService,
      'discount_easy' => l.tagDiscountEasy,
      _ => t,
    };

String timeAgo(AppLocalizations l, DateTime d, DateTime now) {
  final days = now.difference(d).inDays;
  if (days < 1) return l.agoToday;
  if (days < 7) return l.agoDays(days);
  if (days < 30) return l.agoWeeks(days ~/ 7);
  return l.agoMonths(days ~/ 30);
}

/// Receipt number shown on the receipt and the cashier screen: TBT-yymmdd-xxxx (made from the visit).
String receiptCode(String visitId, DateTime jst) {
  final y = (jst.year % 100).toString().padLeft(2, '0');
  final m = jst.month.toString().padLeft(2, '0');
  final d = jst.day.toString().padLeft(2, '0');
  final tail = visitId.length >= 4 ? visitId.substring(visitId.length - 4) : visitId;
  return 'TBT-$y$m$d-${tail.toUpperCase()}';
}

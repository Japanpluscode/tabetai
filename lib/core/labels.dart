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

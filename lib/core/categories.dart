import 'package:flutter/material.dart';

/// The one list of restaurant categories used everywhere
/// (home, Nearby, Restaurants filters, onboarding tastes, restaurant sign-up).
/// Stored in Firestore as the English name.
class Cuisine {
  final String en, ja, emoji;
  final IconData icon;
  const Cuisine(this.en, this.ja, this.emoji, this.icon);
}

const cuisines = <Cuisine>[
  Cuisine('Ramen', 'ラーメン', '🍜', Icons.ramen_dining_outlined),
  Cuisine('Sushi', '寿司', '🍣', Icons.set_meal_outlined),
  Cuisine('Yakiniku', '焼肉', '🍖', Icons.outdoor_grill_outlined),
  Cuisine('Tempura', '天ぷら', '🍤', Icons.lunch_dining_outlined),
  Cuisine('Izakaya', '居酒屋', '🍶', Icons.sports_bar_outlined),
  Cuisine('Soba & Udon', 'そば・うどん', '🍲', Icons.soup_kitchen_outlined),
  Cuisine('Tonkatsu', 'とんかつ', '🍛', Icons.dinner_dining_outlined),
  Cuisine('Okonomiyaki', 'お好み焼き', '🥞', Icons.bakery_dining_outlined),
  Cuisine('Curry', 'カレー', '🍛', Icons.rice_bowl_outlined),
  Cuisine('Seafood', '海鮮', '🦐', Icons.phishing_outlined),
  Cuisine('Italian', 'イタリアン', '🍝', Icons.local_pizza_outlined),
  Cuisine('Chinese', '中華', '🥟', Icons.takeout_dining_outlined),
  Cuisine('Korean', '韓国料理', '🥘', Icons.local_fire_department_outlined),
  Cuisine('Cafe', 'カフェ', '☕', Icons.coffee_outlined),
  Cuisine('Dessert', 'スイーツ', '🍨', Icons.icecream_outlined),
  Cuisine('Bar', 'バー', '🍸', Icons.local_bar_outlined),
  Cuisine('Other', 'その他', '🍽️', Icons.restaurant_outlined),
];

final cuisineNames = [for (final c in cuisines) c.en];

Cuisine? cuisineOf(String en) {
  final k = en == 'Udon / Soba' ? 'Soba & Udon' : en;
  for (final c in cuisines) {
    if (c.en == k) return c;
  }
  return null;
}

/// Cuisine name in the app language (stored values are the English names).
String cuisineLabel(BuildContext context, String c) {
  final k = c == 'Udon / Soba' ? 'Soba & Udon' : c;
  return Localizations.localeOf(context).languageCode == 'ja' ? (cuisineOf(k)?.ja ?? k) : k;
}

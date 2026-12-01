import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';
import 'restaurant_card.dart';

enum SortMode { nearest, discount, rated }

class RestaurantsPage extends ConsumerStatefulWidget {
  const RestaurantsPage({super.key});
  @override
  ConsumerState<RestaurantsPage> createState() => _RestaurantsPageState();
}

class _RestaurantsPageState extends ConsumerState<RestaurantsPage> {
  String _q = '';
  String? _category;
  bool _todayOnly = false;
  SortMode _sort = SortMode.discount;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final rests = ref.watch(restaurantsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.tabRestaurants)),
      body: rests.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorRetry(message: errorText(context, AppError('NETWORK')), retry: l.retry, onRetry: () => ref.invalidate(restaurantsProvider)),
        data: (all) {
          final cats = all.map((r) => r.category).where((c) => c.isNotEmpty).toSet().toList()..sort();
          final now = jstNow();
          var list = all.where((r) {
            if (_q.isNotEmpty && !('${r.nameJa} ${r.nameEn}'.toLowerCase().contains(_q.toLowerCase()))) return false;
            if (_category != null && r.category != _category) return false;
            if (_todayOnly && !r.isDiscountDay(now)) return false;
            return true;
          }).toList();
          switch (_sort) {
            case SortMode.discount:
              list.sort((a, b) => b.percent.compareTo(a.percent));
            case SortMode.rated:
              list.sort((a, b) => b.ratingAvg.compareTo(a.ratingAvg));
            case SortMode.nearest:
              break; // distance sort lives in NearbyPage, which has the GPS fix
          }
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.search, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
                onChanged: (v) => setState(() => _q = v),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
                for (final (label, mode) in [(l.sortDiscount, SortMode.discount), (l.sortRated, SortMode.rated)])
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ChoiceChip(label: Text(label), selected: _sort == mode, onSelected: (_) => setState(() => _sort = mode))),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: FilterChip(label: Text(l.openToday), selected: _todayOnly, onSelected: (v) => setState(() => _todayOnly = v))),
                for (final c in cats)
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: FilterChip(label: Text(c), selected: _category == c, onSelected: (v) => setState(() => _category = v ? c : null))),
              ]),
            ),
            Expanded(
              child: list.isEmpty
                  ? EmptyState(icon: Icons.restaurant, text: l.noRestaurants)
                  : ListView.builder(padding: const EdgeInsets.all(16), itemCount: list.length, itemBuilder: (_, i) => RestaurantCard(r: list[i], lang: lang)),
            ),
          ]);
        },
      ),
    );
  }
}

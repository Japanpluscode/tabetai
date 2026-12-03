import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../services/local_prefs.dart';
import '../../services/providers.dart';
import '../restaurants/restaurants_page.dart';

class FavouritesPage extends ConsumerWidget {
  const FavouritesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final favs = ref.watch(favouritesProvider);
    final rests = ref.watch(restaurantsProvider);
    return PageScaffold(
      title: l.favTitle,
      child: rests.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(restaurantsProvider)),
        data: (all) {
          final list = all.where((r) => favs.contains(r.id)).toList();
          if (list.isEmpty) return EmptyState(icon: Icons.favorite_border, text: '${l.favEmpty}\n${l.favEmptySub}');
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) => RestaurantTile(r: list[i], lang: lang),
          );
        },
      ),
    );
  }
}

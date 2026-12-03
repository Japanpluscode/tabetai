import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../services/providers.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final list = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.notifications), actions: [
        TextButton(onPressed: () => ref.read(repoProvider).markAllRead(), child: Text(l.markAllRead)),
      ]),
      body: list.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(notificationsProvider)),
        data: (items) => items.isEmpty
            ? EmptyState(icon: Icons.notifications_none, text: l.noNotifications)
            : ListView(children: [
                for (final n in items)
                  Dismissible(
                    key: ValueKey(n.id),
                    onDismissed: (_) => ref.read(repoProvider).deleteNotification(n.id),
                    background: Container(color: T.red),
                    child: ListTile(
                      tileColor: n.read ? null : Colors.white,
                      title: Text(n.title, style: TextStyle(fontWeight: n.read ? FontWeight.w500 : FontWeight.w800)),
                      subtitle: Text(n.body),
                      onTap: () {
                        if (n.link.startsWith('/')) context.push(n.link);
                      },
                    ),
                  ),
              ]),
      ),
    );
  }
}

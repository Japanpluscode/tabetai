import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/app_localizations.dart';

/// Side menu. Pages opened from here get ?menu=1 so Back reopens the menu.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    Widget row(IconData i, String t, String path) => ListTile(
          leading: Icon(i),
          title: Text(t),
          onTap: () {
            Navigator.of(context).pop();
            context.push(path);
          },
        );
    return Drawer(
      child: SafeArea(
        child: ListView(children: [
          const SizedBox(height: 12),
          row(Icons.receipt_long, l.receipts, '/receipts?menu=1'),
          row(Icons.confirmation_number_outlined, l.coupons, '/coupons'),
          row(Icons.emoji_events_outlined, l.badgesTitle, '/badges?menu=1'),
          row(Icons.notifications_none, l.notifications, '/notifications'),
          row(Icons.settings_outlined, l.settings, '/settings'),
          row(Icons.support_agent, l.support, '/support'),
          row(Icons.description_outlined, l.terms, '/terms'),
          row(Icons.privacy_tip_outlined, l.privacyPolicy, '/privacy'),
        ]),
      ),
    );
  }
}

/// Key of the shell Scaffold so a page opened from the menu can reopen it on Back.
final shellKey = GlobalKey<ScaffoldState>();

/// Back for pages that may be opened from the menu: reopen the menu in that case.
void backOrMenu(BuildContext context, bool fromMenu) {
  if (context.canPop()) context.pop();
  if (fromMenu) {
    WidgetsBinding.instance.addPostFrameCallback((_) => shellKey.currentState?.openDrawer());
  }
}

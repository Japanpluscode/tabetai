import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import 'drawer.dart';

/// Bottom bar: Home, Restaurants, Scan (center), Stamps, Profile.
class MainShell extends StatelessWidget {
  final String location;
  final Widget child;
  const MainShell({super.key, required this.location, required this.child});

  int get _index {
    if (location.startsWith('/restaurants')) return 1;
    if (location.startsWith('/stamps')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    Widget item(int i, IconData icon, String label, String path) => Expanded(
          child: InkWell(
            onTap: () => context.go(path),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon, color: _index == i ? T.orange : T.mute),
                Text(label,
                    style: TextStyle(
                        fontSize: 11, color: _index == i ? T.orange : T.mute)),
              ]),
            ),
          ),
        );
    return Scaffold(
      key: shellKey,
      drawer: const AppDrawer(),
      body: child,
      bottomNavigationBar: Container(
        color: Colors.white,
        child: SafeArea(
          // The bar is only as tall as its tallest item (also with large text sizes): without this the
          // Center holding the Scan button grows to the whole screen and leaves the page no room.
          child: IntrinsicHeight(
            child: Row(children: [
              item(0, Icons.home_rounded, l.tabHome, '/home'),
              item(1, Icons.restaurant_rounded, l.tabRestaurants,
                  '/restaurants'),
              Expanded(
                child: Center(
                  child: Transform.translate(
                    offset: const Offset(0, -10),
                    child: FloatingActionButton(
                      heroTag: 'scan',
                      backgroundColor: T.orange,
                      foregroundColor: Colors.white,
                      onPressed: () => context.push('/scan'),
                      child: const Icon(Icons.qr_code_scanner_rounded),
                    ),
                  ),
                ),
              ),
              item(3, Icons.local_activity_rounded, l.tabStamps, '/stamps'),
              item(4, Icons.person_rounded, l.tabProfile, '/profile'),
            ]),
          ),
        ),
      ),
    );
  }
}

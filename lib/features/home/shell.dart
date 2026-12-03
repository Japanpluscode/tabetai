import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import 'drawer.dart';

/// Bottom bar: Home, Stamps, Scan (raised, pink), Nearby, Restaurants.
class MainShell extends StatelessWidget {
  final String location;
  final Widget child;
  const MainShell({super.key, required this.location, required this.child});

  String get _active {
    if (location.startsWith('/restaurants')) return 'restaurants';
    if (location.startsWith('/nearby')) return 'nearby';
    if (location.startsWith('/stamps')) return 'stamps';
    if (location.startsWith('/home')) return 'home';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final a = _active;
    Widget tab(String id, String icon, String label, String path,
        {bool fill = false}) {
      final on = a == id;
      return Expanded(
          child: InkWell(
        onTap: () => context.go(path),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icn(icon, color: on ? T.pink : T.muted, filled: fill && on),
            const SizedBox(height: 4),
            Text(label,
                maxLines: 1,
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: on ? T.pink : T.muted)),
          ]),
        ),
      ));
    }

    return Scaffold(
      key: shellKey,
      drawer: const AppDrawer(),
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: T.border)),
          boxShadow: [
            BoxShadow(
                color: Color(0x14B4508C), blurRadius: 16, offset: Offset(0, -4))
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 8),
            child: Row(children: [
              tab('home', Ic.home, l.tabHome, '/home', fill: true),
              tab('stamps', Ic.stamps, l.tabStamps, '/stamps'),
              Expanded(
                  child: InkWell(
                onTap: () => context.push('/scan'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: T.pink,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                              color: Color(0x59E8197A),
                              blurRadius: 10,
                              offset: Offset(0, 3))
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icn(Ic.scan,
                          color: Colors.white, size: 22, stroke: 2),
                    ),
                    const SizedBox(height: 4),
                    Text(l.tabScan,
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: T.muted)),
                  ]),
                ),
              )),
              tab('nearby', Ic.pin, l.tabNearby, '/nearby'),
              tab('restaurants', Ic.fork, l.tabRestaurants, '/restaurants'),
            ]),
          ),
        ),
      ),
    );
  }
}

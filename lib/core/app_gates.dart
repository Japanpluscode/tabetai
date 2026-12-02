import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart';
import '../l10n/app_localizations.dart';
import '../services/app_state_providers.dart';
import 'constants.dart';
import 'theme.dart';

/// Wraps the whole app: offline banner on top, blocking update screen above everything.
class AppGates extends ConsumerWidget {
  final Widget child;
  const AppGates({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(onlineProvider).valueOrNull ?? true;
    final mustUpdate = ref.watch(forceUpdateProvider).valueOrNull ?? false;
    return Stack(children: [
      Column(children: [
        if (!online) const OfflineBanner(),
        // The banner already covers the status bar, so pages below must not add that padding again.
        Expanded(child: online ? child : MediaQuery.removePadding(context: context, removeTop: true, child: child)),
      ]),
      if (mustUpdate) const Positioned.fill(child: ForceUpdateScreen()),
    ]);
  }
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Material(
      color: T.ink,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Center(child: Text(l.offlineBanner, key: const Key('offlineBanner'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12))),
        ),
      ),
    );
  }
}

class ForceUpdateScreen extends StatelessWidget {
  const ForceUpdateScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final url = defaultTargetPlatform == TargetPlatform.iOS ? K.iosStoreUrl : K.androidStoreUrl;
    return Material(
      color: T.bg,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.system_update, size: 64, color: T.orange),
              const SizedBox(height: 16),
              Text(l.forceUpdateTitle, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
              const SizedBox(height: 8),
              Text(l.forceUpdateBody, textAlign: TextAlign.center, style: const TextStyle(color: T.mute)),
              const SizedBox(height: 24),
              ElevatedButton(key: const Key('openStore'), onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication), child: Text(l.forceUpdateBtn)),
            ]),
          ),
        ),
      ),
    );
  }
}

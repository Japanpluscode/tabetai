import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// Shown once at app start, above everything: the word "tabetai" appears letter by letter on the app pink,
/// then the tagline, then the whole screen fades out. The native splash before it is the same pink, so there is no flash.
class SplashOverlay extends StatefulWidget {
  const SplashOverlay({super.key});
  @visibleForTesting
  static void reset() => _SplashOverlayState._shown = false;
  @override
  State<SplashOverlay> createState() => _SplashOverlayState();
}

class _SplashOverlayState extends State<SplashOverlay> with SingleTickerProviderStateMixin {
  static bool _shown = false; // only once per app start
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _done = _shown;
    _shown = true;
    if (_done) return;
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() => _done = true);
    });
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return const SizedBox.shrink();
    if (MediaQuery.of(context).disableAnimations) {
      // Reduced motion: no splash animation at all.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _done = true);
      });
      return const SizedBox.shrink();
    }
    const word = 'tabetai';
    final tagline = AppLocalizations.of(context)?.tagline ?? '';
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value;
        final out = Curves.easeIn.transform(((t - .84) / .16).clamp(0.0, 1.0));
        return IgnorePointer(
          ignoring: out > .5,
          child: Opacity(
            opacity: 1 - out,
            child: Material(
              color: Colors.transparent,
              child: Container(
                key: const Key('splash'),
                width: double.infinity,
                height: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFFE8197A), Color(0xFFF673AC)], begin: Alignment(-.5, -1), end: Alignment(.5, 1)),
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    for (var i = 0; i < word.length; i++) _Letter(word[i], _letterT(t, i)),
                  ]),
                  const SizedBox(height: 14),
                  Opacity(
                    opacity: Curves.easeOut.transform(((t - .50) / .2).clamp(0.0, 1.0)),
                    child: Transform.translate(
                      offset: Offset(0, 10 * (1 - Curves.easeOut.transform(((t - .50) / .2).clamp(0.0, 1.0)))),
                      child: Text(tagline, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500, letterSpacing: .3)),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        );
      },
    );
  }

  /// 0..1 progress of letter [i]: each letter starts a little after the one before.
  double _letterT(double t, int i) => ((t - .04 - i * .045) / .26).clamp(0.0, 1.0);
}

class _Letter extends StatelessWidget {
  final String ch;
  final double p;
  const _Letter(this.ch, this.p);
  @override
  Widget build(BuildContext context) {
    final move = Curves.easeOutBack.transform(p);
    return Opacity(
      opacity: Curves.easeOut.transform(p),
      child: Transform.translate(
        offset: Offset(0, 34 * (1 - move)),
        child: Transform.scale(scale: .7 + .3 * move, child: Text(ch, style: logoStyle(size: 64, color: Colors.white))),
      ),
    );
  }
}

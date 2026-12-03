import 'dart:async';
import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'constants.dart';
import 'icons.dart';
import 'theme.dart';
import '../l10n/app_localizations.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: T.card,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  const Pill(this.text, {super.key, this.color = T.orange});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(99)),
        child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const EmptyState({super.key, required this.icon, required this.text, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 56, color: T.mute),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: T.mute)),
            if (action != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(onPressed: onAction, child: Text(action!)),
            ],
          ]),
        ),
      );
}

class ErrorRetry extends StatelessWidget {
  final String message;
  final String retry;
  final VoidCallback onRetry;
  const ErrorRetry({super.key, required this.message, required this.retry, required this.onRetry});
  @override
  Widget build(BuildContext context) => EmptyState(icon: Icons.wifi_off, text: message, action: retry, onAction: onRetry);
}

/// Press and hold for [K.holdToCloseMs] to trigger [onDone]. Used on the cashier screen.
class HoldToClose extends StatefulWidget {
  final String label;
  final VoidCallback onDone;
  const HoldToClose({super.key, required this.label, required this.onDone});
  @override
  State<HoldToClose> createState() => _HoldToCloseState();
}

class _HoldToCloseState extends State<HoldToClose> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: K.holdToCloseMs))
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) widget.onDone();
        });
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTapDown: (_) => _c.forward(),
        onTapUp: (_) => _c.reverse(),
        onTapCancel: () => _c.reverse(),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => Container(
            height: 58,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.withValues(alpha: .4))),
            clipBehavior: Clip.antiAlias,
            child: Stack(children: [
              FractionallySizedBox(widthFactor: _c.value, child: Container(color: Colors.white.withValues(alpha: .3))),
              Center(child: Text(widget.label, style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 16))),
            ]),
          ),
        ),
      );
}

/// Keeps the screen awake while mounted.
class KeepAwake extends StatefulWidget {
  final Widget child;
  const KeepAwake({super.key, required this.child});
  @override
  State<KeepAwake> createState() => _KeepAwakeState();
}

class _KeepAwakeState extends State<KeepAwake> {
  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

String yen(num v) {
  final s = v.round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '¥$b';
}

Timer? debounce(Timer? t, Duration d, VoidCallback f) {
  t?.cancel();
  return Timer(d, f);
}

/// Mockup page header: "‹ Back", big title, muted sub line. [trailing] sits on the title row.
class PageHeader extends StatelessWidget {
  final String title;
  final String? sub;
  final VoidCallback? onBack;
  final Widget? trailing;
  const PageHeader({super.key, required this.title, this.sub, this.onBack, this.trailing});
  @override
  Widget build(BuildContext context) {
    final back = AppLocalizations.of(context)!.back;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          onTap: onBack ?? () => Navigator.of(context).maybePop(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icn(Ic.back, size: 20, color: T.muted),
              const SizedBox(width: 6),
              Text(back, style: const TextStyle(color: T.muted, fontSize: 14)),
            ]),
          ),
        ),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.5))),
          if (trailing != null) trailing!,
        ]),
        if (sub != null) ...[
          const SizedBox(height: 10),
          Text(sub!, style: const TextStyle(fontSize: 13, color: T.muted, height: 1.4)),
        ],
      ]),
    );
  }
}

/// Page with the mockup header (Back, big title) above [child].
class PageScaffold extends StatelessWidget {
  final String title;
  final String? sub;
  final Widget child;
  final Widget? fab;
  final Widget? trailing;
  const PageScaffold({super.key, required this.title, required this.child, this.sub, this.fab, this.trailing});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: T.bg,
        floatingActionButton: fab,
        body: SafeArea(
          child: Column(children: [
            PageHeader(
              title: title,
              sub: sub,
              trailing: trailing,
              onBack: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : null,
            ),
            Expanded(child: child),
          ]),
        ),
      );
}

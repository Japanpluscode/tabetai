import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_brightness/screen_brightness.dart';
import '../../core/labels.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/notification_service.dart';
import '../../services/providers.dart';

class CashierArgs {
  final bool noBill, coupon;
  final String visitId, restaurantName;
  final BillResult result;
  final int percent;
  CashierArgs({required this.visitId, required this.result, required this.restaurantName, required this.percent, this.noBill = false, this.coupon = false});
}

/// "Show to the cashier" screen (blueprint 6.9).
/// - Big header, date as large as the amount, no "View receipt".
/// - Cannot be closed by tapping: press and hold 2 seconds.
/// - Screen stays awake and bright; Back shows a warning and does not close.
class CashierPage extends StatefulWidget {
  final CashierArgs args;
  const CashierPage({super.key, required this.args});
  @override
  State<CashierPage> createState() => _CashierPageState();
}

class _CashierPageState extends State<CashierPage> {
  @override
  void initState() {
    super.initState();
    ScreenBrightness().setApplicationScreenBrightness(1.0).catchError((_) {});
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _tick.cancel();
    ScreenBrightness().resetApplicationScreenBrightness().catchError((_) {});
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Future<void> _warn() async {
    final l = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.closeWarning),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(l.back))],
      ),
    );
  }

  Future<void> _close() async {
    final r = widget.args.result;
    final l = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        title: Text(r.couponCreated ? l.couponUnlocked : l.stampEarned),
        content: Text('${r.couponCreated ? l.couponUnlockedBody(widget.args.restaurantName) : '${r.stampCount} / 4'}\n\n${l.oneADay}', key: const Key('oneADayNote')),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(l.done))],
      ),
    );
    // Ask for push permission after the FIRST successful visit, never at launch.
    await NotificationService.requestPermission();
    await NotificationService.registerToken();
    if (!mounted) return;
    // A good moment to ask for a rating: after the 3rd successful discount, then every 4 months at most.
    final container = ProviderScope.containerOf(context);
    bool ask = false;
    try {
      ask = await container.read(rateServiceProvider).visitDone();
    } catch (_) {}
    if (!mounted) return;
    if (ask) container.read(ratePromptProvider.notifier).state = true;
    context.go('/home');
  }

  late final DateTime _shownAt = DateTime.now();
  late final Timer _tick = Timer.periodic(const Duration(seconds: 1), (_) {
    if (mounted) setState(() {});
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final a = widget.args;
    _tick; // start the clock
    final now = DateTime.now().toUtc().add(const Duration(hours: 9));
    final dateBig = DateFormat('MMM d, yyyy', lang).format(now);
    final time = DateFormat('HH:mm').format(now);
    final left = const Duration(minutes: 15) - DateTime.now().difference(_shownAt);
    final remain = left.isNegative ? Duration.zero : left;
    final clock = '${remain.inMinutes.toString().padLeft(2, '0')}:${(remain.inSeconds % 60).toString().padLeft(2, '0')}';
    final code = receiptCode(a.visitId, now);
    const muted = Color(0xFF9A6080);
    Widget meta(String k, Widget v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(k, style: const TextStyle(fontSize: 13, color: muted)),
            v,
          ]),
        );
    Widget chip(String t, Color bg, Color fg) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
          child: Text(t, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: fg)),
        );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _warn();
      },
      child: KeepAwake(
        child: Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B8A55), Color(0xFF076B42)]),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.check_rounded, size: 40, color: Color(0xFF0B8A55)),
                  ),
                  const SizedBox(height: 14),
                  Text(l.showCashier, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900, height: 1.05, letterSpacing: -.5)),
                  const SizedBox(height: 8),
                  Text(a.coupon ? l.cashCouponApplied(a.percent) : l.cashApplied(a.percent), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 8))],
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                        Text(a.restaurantName.toUpperCase(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: muted, letterSpacing: 1)),
                        Column(children: [
                          Text(l.cashDate, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: muted, letterSpacing: 1)),
                          FittedBox(child: Text(dateBig, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: -1.5, height: 1.1))),
                          Text(time, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                        ]),
                        Column(children: [
                          Text(l.cashPay, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: muted, letterSpacing: 1)),
                          FittedBox(child: Text(yen(a.result.payable), style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w900, letterSpacing: -2, height: 1.05))),
                          Text.rich(TextSpan(style: const TextStyle(fontSize: 14, color: muted), children: [
                            TextSpan(text: yen(a.result.billTotal), style: const TextStyle(decoration: TextDecoration.lineThrough)),
                            TextSpan(text: ' · ${l.cashSave} '),
                            TextSpan(text: yen(a.result.discountAmount), style: const TextStyle(color: T.green, fontWeight: FontWeight.w800)),
                          ])),
                        ]),
                        Column(children: [
                          const Divider(height: 1, color: Color(0xFFEFE3EA)),
                          const SizedBox(height: 6),
                          meta(l.cashReceipt, Text(code, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800))),
                          meta(a.noBill ? l.cashNoBill : l.cashAi,
                              a.noBill ? chip(l.cashReview, const Color(0xFFFFF0D6), const Color(0xFFB86E00)) : chip(l.cashVerified, const Color(0xFFE4F6EC), T.green)),
                          const SizedBox(height: 6),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(color: const Color(0xFFF4E8EF), borderRadius: BorderRadius.circular(14)),
                            alignment: Alignment.center,
                            child: Text.rich(TextSpan(style: const TextStyle(fontSize: 13, color: muted), children: [
                              TextSpan(text: '${l.cashValid} '),
                              TextSpan(text: clock, style: const TextStyle(fontWeight: FontWeight.w900, color: T.ink)),
                            ])),
                          ),
                        ]),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 16),
                  HoldToClose(label: l.holdToClose, onDone: _close),
                  const SizedBox(height: 10),
                  Text(l.cashNote, style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 12)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

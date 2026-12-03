import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_brightness/screen_brightness.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/notification_service.dart';

class CashierArgs {
  final String visitId, restaurantName;
  final BillResult result;
  final int percent;
  CashierArgs({required this.visitId, required this.result, required this.restaurantName, required this.percent});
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
        content: Text(r.couponCreated ? l.couponUnlockedBody(widget.args.restaurantName) : '${r.stampCount} / 4'),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(l.done))],
      ),
    );
    // Ask for push permission after the FIRST successful visit, never at launch.
    await NotificationService.requestPermission();
    await NotificationService.registerToken();
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final a = widget.args;
    final now = DateTime.now().toUtc().add(const Duration(hours: 9));
    final date = '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}  ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _warn();
      },
      child: KeepAwake(
        child: Scaffold(
          backgroundColor: const Color(0xFF0B8A55),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: const Icon(Icons.check_rounded, size: 40, color: Color(0xFF0B8A55)),
                ),
                const SizedBox(height: 12),
                Text(l.showCashier, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, height: 1.1)),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                      Text(a.restaurantName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      // Date and time: same size as the amount.
                      FittedBox(child: Text(date, style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w900))),
                      const Divider(),
                      _line(l.billBefore, yen(a.result.billTotal)),
                      _line('${l.youSave} (${a.percent}%)', '-${yen(a.result.discountAmount)}'),
                      const Divider(),
                      Text(l.youPay, style: const TextStyle(fontSize: 18, color: T.mute)),
                      FittedBox(child: Text(yen(a.result.payable), style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: T.ink))),
                    ]),
                  ),
                ),
                const SizedBox(height: 16),
                HoldToClose(label: l.holdToClose, onDone: _close),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _line(String a, String b) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(a, style: const TextStyle(fontSize: 18)),
        Text(b, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
      ]);
}

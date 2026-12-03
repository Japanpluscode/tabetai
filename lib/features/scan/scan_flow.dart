import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/location_service.dart';
import '../../services/notification_service.dart';
import '../../services/paywall_service.dart';
import '../../services/providers.dart';
import 'cashier_page.dart';

enum _Step { precheck, qr, bill, amount, belowMin }

/// Full-screen scan flow. Blueprint 3.1 (pre-check), 3.3 (QR), 3.4 (bill), 3.5 (result).
/// The camera for QR only opens after the server confirms every pre-check.
class ScanFlow extends ConsumerStatefulWidget {
  final String? restaurantId;
  final String? couponId;
  const ScanFlow({super.key, this.restaurantId, this.couponId});
  @override
  ConsumerState<ScanFlow> createState() => _ScanFlowState();
}

class _ScanFlowState extends ConsumerState<ScanFlow> {
  _Step _step = _Step.precheck;
  String? _error;
  bool _needsPhone = false;
  LocStatus? _locStatus;
  String? _rid;
  Restaurant? _rest;
  double _lat = 0, _lng = 0, _acc = 0;
  StartVisitResult? _visit;
  CameraController? _cam;
  File? _photo;
  final _amount = TextEditingController();
  bool _busy = false;
  bool _handled = false;
  // pre-check progress: 0 location, 1 day, 2 restaurant
  int _progress = 0;
  List<Restaurant> _choices = const [];
  int? _readBill; // amount the server read, shown on the below-minimum screen

  @override
  void initState() {
    super.initState();
    _rid = widget.restaurantId;
    WidgetsBinding.instance.addPostFrameCallback((_) => _precheck());
  }

  @override
  void dispose() {
    _cam?.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _fail(Object e) {
    if (!mounted) return;
    if (e is AppError && e.code == 'SUBSCRIPTION_REQUIRED') {
      // Show the paywall again, even if the user pressed "Not now" earlier this session.
      PaywallService.dismissedThisSession = false;
      ref.read(wallVisibleProvider.notifier).state = true;
    }
    setState(() {
      _busy = false;
      _error = errorText(context, e);
      _needsPhone = e is AppError && e.code == 'PHONE_REQUIRED';
    });
  }

  Future<void> _precheck() async {
    setState(() {
      _error = null;
      _progress = 0;
      _choices = const [];
    });
    // 1. only paying users scan. The server enforces it too; check here to show the paywall at once.
    AppUser? user = ref.read(userProvider).valueOrNull;
    if (user == null) {
      // Not loaded yet (the screen was opened straight away): wait a moment for it.
      try {
        user = await ref.read(userProvider.future).timeout(const Duration(seconds: 3));
      } catch (_) {}
    }
    if (!mounted) return;
    if (user != null && !user.subscribed) return _fail(AppError('SUBSCRIPTION_REQUIRED'));

    // 2. location permission and service
    final st = await LocationService.status(request: true);
    if (!mounted) return;
    if (st != LocStatus.ok) {
      setState(() => _locStatus = st);
      return;
    }
    setState(() => _locStatus = LocStatus.ok);

    // 3. fresh GPS fix (accuracy <= 50 m, no mock)
    try {
      final p = await LocationService.fix();
      _lat = p.latitude;
      _lng = p.longitude;
      _acc = p.accuracy;
    } catch (e) {
      return _fail(e);
    }
    setState(() => _progress = 1);

    // 4. which restaurant? use the one chosen, else the nearest within its radius
    final all = ref.read(restaurantsProvider).valueOrNull ?? const <Restaurant>[];
    if (_rid == null) {
      final near = all.where((r) => LocationService.distance(_lat, _lng, r.lat, r.lng) <= r.radiusM).toList();
      if (near.isEmpty) return _fail(AppError('TOO_FAR'));
      if (near.length > 1) {
        setState(() => _choices = near);
        return;
      }
      _rid = near.first.id;
    }
    final match = all.where((r) => r.id == _rid);
    _rest = match.isEmpty ? null : match.first;
    await _serverCheck();
  }

  Future<void> _serverCheck() async {
    setState(() => _progress = 2);
    try {
      // The server repeats distance, day, hours, subscription and suspension checks.
      // On a wrong day it throws WRONG_DAY and the camera NEVER opens.
      await ref.read(scanServiceProvider).checkEligibility(_rid!, _lat, _lng, _acc, couponId: widget.couponId);
    } catch (e) {
      return _fail(e);
    }
    if (!mounted) return;
    setState(() => _step = _Step.qr);
  }

  // ---- QR ----
  Future<void> _onQr(BarcodeCapture cap) async {
    if (_handled || _busy) return;
    final raw = cap.barcodes.isEmpty ? null : cap.barcodes.first.rawValue;
    if (raw == null) return;
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.scheme != 'tabetai' || uri.host != 'r' || uri.pathSegments.isEmpty) {
      return _fail(AppError('QR_INVALID'));
    }
    final qrRid = uri.pathSegments.first;
    if (qrRid != _rid) return _fail(AppError('QR_INVALID'));
    final token = uri.queryParameters['t'] ?? '';
    _handled = true;
    setState(() => _busy = true);
    try {
      final id = await NotificationService.deviceId();
      _visit = await ref.read(scanServiceProvider).startVisit(
            rid: _rid!, qrToken: token, lat: _lat, lng: _lng, acc: _acc, deviceId: id, couponId: widget.couponId);
      await _openBillCamera();
    } catch (e) {
      _handled = false;
      _fail(e);
    }
  }

  // ---- Bill photo: live camera only, no gallery anywhere ----
  Future<void> _openBillCamera() async {
    final cams = await availableCameras();
    final back = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cams.first);
    _cam = CameraController(back, ResolutionPreset.high, enableAudio: false);
    await _cam!.initialize();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _photo = null;
      _step = _Step.bill;
    });
  }

  Future<void> _take() async {
    final f = await _cam!.takePicture();
    setState(() => _photo = File(f.path));
  }

  Future<void> _usePhoto() async {
    setState(() => _step = _Step.amount);
  }

  // ---- Amount + submit ----
  Future<void> _confirm() async {
    final amount = int.tryParse(_amount.text.replaceAll(RegExp(r'[^0-9]'), ''));
    if (amount == null || amount <= 0 || _photo == null || _visit == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await ref.read(scanServiceProvider).submitBill(_visit!.visitId, _photo!, amount);
      if (!mounted) return;
      context.pushReplacement('/cashier', extra: CashierArgs(visitId: _visit!.visitId, result: res, restaurantName: _rest?.name(ref.read(localeProvider).languageCode) ?? '', percent: _visit!.percent));
    } catch (e) {
      if (e is AppError && e.code == 'BELOW_MINIMUM') {
        // The server read the bill (AI) and it is under the restaurant's minimum.
        // The visit is NOT consumed. Show the explanation screen.
        if (!mounted) return;
        setState(() {
          _busy = false;
          _readBill = (e.data['billTotal'] as num?)?.toInt() ?? amount;
          _step = _Step.belowMin;
        });
        return;
      }
      _fail(e);
    }
  }

  Future<bool> _confirmExit() async {
    if (_step == _Step.precheck || _visit == null) return true;
    final l = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.cancelVisitQ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.back)),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(l.cancel)),
        ],
      ),
    );
    if (ok == true) {
      try {
        await ref.read(scanServiceProvider).cancelStarted(_visit!.visitId);
      } catch (_) {}
    }
    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final dark = _step == _Step.qr || _step == _Step.bill;
    final stepNo = switch (_step) { _Step.precheck || _Step.qr => 0, _Step.bill => 1, _ => 2 };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmExit() && context.mounted) context.pop();
      },
      child: Scaffold(
        backgroundColor: dark ? const Color(0xFF1A1418) : T.bg,
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(children: [
                InkWell(
                  onTap: () async {
                    if (await _confirmExit() && context.mounted) context.pop();
                  },
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                        color: dark ? Colors.white.withValues(alpha: .15) : Colors.white, shape: BoxShape.circle),
                    child: Icon(Icons.close, size: 20, color: dark ? Colors.white : T.ink),
                  ),
                ),
                Expanded(
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (var i = 0; i < 3; i++)
                      Container(
                        width: i == stepNo ? 22 : 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                            color: i == stepNo ? T.pink : (dark ? Colors.white24 : T.dotOff),
                            borderRadius: BorderRadius.circular(4)),
                      ),
                  ]),
                ),
                const SizedBox(width: 38),
              ]),
            ),
            Expanded(
              child: switch (_step) {
                _Step.precheck => _buildPrecheck(l),
                _Step.qr => _buildQr(l),
                _Step.bill => _buildBill(l),
                _Step.amount => _buildAmount(l),
                _Step.belowMin => _buildBelowMin(l),
              },
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildPrecheck(AppLocalizations l) {
    if (_locStatus != null && _locStatus != LocStatus.ok) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.location_off, size: 64, color: T.orange),
          const SizedBox(height: 16),
          Text(l.locTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
          const SizedBox(height: 8),
          Text(l.locBody, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              if (_locStatus == LocStatus.serviceOff) {
                await LocationService.openLocationSettings();
              } else if (_locStatus == LocStatus.deniedForever) {
                await LocationService.openAppSettings();
              }
              _precheck();
            },
            child: Text(_locStatus == LocStatus.denied ? l.locAllow : l.openSettings),
          ),
        ]),
      );
    }
    if (_choices.isNotEmpty) {
      final lang = ref.read(localeProvider).languageCode;
      return ListView(padding: const EdgeInsets.all(16), children: [
        for (final r in _choices)
          AppCard(
            onTap: () {
              _rid = r.id;
              _rest = r;
              setState(() => _choices = const []);
              _serverCheck();
            },
            child: Row(children: [
              Expanded(child: Text(r.name(lang), style: const TextStyle(fontWeight: FontWeight.w700))),
              Text('${LocationService.distance(_lat, _lng, r.lat, r.lng).round()} m'),
            ]),
          ),
      ]);
    }
    if (_error != null) {
      return _ErrorCard(message: _error!, retry: l.retry, onRetry: () {
        _rid = widget.restaurantId;
        _precheck();
      }, useCoupon: _canOfferCoupon() ? l.useMyCoupon : null, onCoupon: _offerCoupon,
          verifyPhone: _needsPhone ? l.verifyPhoneRow : null, onVerifyPhone: () => context.push('/verify-phone'));
    }
    Widget dot(int i, String t) => ListTile(
          leading: i < _progress ? const Icon(Icons.check_circle, color: T.green) : (i == _progress ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.circle_outlined)),
          title: Text(t),
        );
    return ListView(padding: const EdgeInsets.all(24), children: [dot(0, l.checkLocation), dot(1, l.checkDay), dot(2, l.checkRestaurant)]);
  }

  bool _canOfferCoupon() {
    if (_rid == null || widget.couponId != null) return false;
    final coupons = ref.read(couponsProvider).valueOrNull ?? const <Coupon>[];
    return _error != null && coupons.any((c) => c.rid == _rid && c.isAvailable);
  }

  void _offerCoupon() {
    final coupons = ref.read(couponsProvider).valueOrNull ?? const <Coupon>[];
    final c = coupons.firstWhere((c) => c.rid == _rid && c.isAvailable);
    context.pushReplacement('/scan?rid=$_rid&coupon=${c.id}');
  }

  Widget _corner(Alignment al) {
    final top = al.y < 0, left = al.x < 0;
    return Align(
      alignment: al,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          border: Border(
            top: top ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
            bottom: top ? BorderSide.none : const BorderSide(color: Colors.white, width: 3),
            left: left ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
            right: left ? BorderSide.none : const BorderSide(color: Colors.white, width: 3),
          ),
          borderRadius: BorderRadius.only(
            topLeft: top && left ? const Radius.circular(14) : Radius.zero,
            topRight: top && !left ? const Radius.circular(14) : Radius.zero,
            bottomLeft: !top && left ? const Radius.circular(14) : Radius.zero,
            bottomRight: !top && !left ? const Radius.circular(14) : Radius.zero,
          ),
        ),
      ),
    );
  }

  Widget _buildQr(AppLocalizations l) => Stack(children: [
        Positioned.fill(
          child: Center(
            child: SizedBox(
              width: 260,
              height: 260,
              child: ClipRRect(borderRadius: BorderRadius.circular(16), child: MobileScanner(onDetect: _onQr)),
            ),
          ),
        ),
        Positioned.fill(
          child: Center(
            child: SizedBox(
              width: 290,
              height: 290,
              child: Stack(children: [
                _corner(Alignment.topLeft),
                _corner(Alignment.topRight),
                _corner(Alignment.bottomLeft),
                _corner(Alignment.bottomRight),
              ]),
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          top: 8,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.tabScan, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.5)),
            const SizedBox(height: 6),
            Text(_error ?? l.scanQrHint, style: const TextStyle(color: Color(0xFFC9BDC4), fontSize: 13)),
          ]),
        ),
        if (_busy) const Center(child: CircularProgressIndicator()),
      ]);

  Widget _buildBill(AppLocalizations l) {
    if (_cam == null || !_cam!.value.isInitialized) return const Center(child: CircularProgressIndicator());
    return Column(children: [
      Expanded(child: _photo == null ? CameraPreview(_cam!) : Image.file(_photo!, fit: BoxFit.contain)),
      Padding(
        padding: const EdgeInsets.all(16),
        child: _photo == null
            ? ElevatedButton(onPressed: _take, child: Text(l.takePhoto))
            : Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => setState(() => _photo = null), child: Text(l.retake))),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton(onPressed: _usePhoto, child: Text(l.usePhoto))),
              ]),
      ),
    ]);
  }

  Widget _buildAmount(AppLocalizations l) {
    final amount = int.tryParse(_amount.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final pct = _visit?.percent ?? 0;
    final saved = (amount * pct / 100).floor();
    final min = _rest?.minPurchase; // display only; the server decides
    return ListView(padding: const EdgeInsets.all(20), children: [
      Container(
        padding: const EdgeInsets.all(22),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [T.pink, T.pinkLight], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Color(0x4DE8197A), blurRadius: 20, offset: Offset(0, 6))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.youPay.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(yen(amount - saved), style: const TextStyle(color: Colors.white, fontSize: 52, fontWeight: FontWeight.w900, letterSpacing: -1.5)),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
              child: Text('${l.billBefore} ${yen(amount)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Text('-$pct% · ${l.youSave} ${yen(saved)}', style: const TextStyle(color: T.pink, fontWeight: FontWeight.w800, fontSize: 12)),
            ),
          ]),
        ]),
      ),
      Text(l.billAmount, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
      const SizedBox(height: 8),
      TextField(
        controller: _amount,
        keyboardType: TextInputType.number,
        autofocus: true,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(prefixText: '¥ ', border: OutlineInputBorder()),
        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 16),
      AppCard(child: Column(children: [
        _row(l.billBefore, yen(amount)),
        _row('${l.youSave} ($pct%)', '-${yen(saved)}'),
        const Divider(),
        _row(l.youPay, yen(amount - saved), bold: true),
      ])),
      if (min != null && amount > 0 && amount < min)
        AppCard(child: Row(children: [
          const Icon(Icons.warning_amber_rounded, color: T.red),
          const SizedBox(width: 10),
          Expanded(child: Text(l.belowMinWarn(yen(min)), style: const TextStyle(color: T.red, fontWeight: FontWeight.w600))),
        ])),
      if (_error != null) Text(_error!, style: const TextStyle(color: T.red)),
      const SizedBox(height: 8),
      ElevatedButton(onPressed: amount > 0 && !_busy ? _confirm : null, child: _busy ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(l.confirm)),
      TextButton(onPressed: () => setState(() { _photo = null; _step = _Step.bill; }), child: Text(l.retake)),
    ]);
  }

  Widget _buildBelowMin(AppLocalizations l) {
    final name = _rest?.name(ref.read(localeProvider).languageCode) ?? '';
    final min = _rest?.minPurchase ?? 1000;
    return ListView(padding: const EdgeInsets.all(24), children: [
      const SizedBox(height: 24),
      const Icon(Icons.info_outline_rounded, size: 72, color: T.orange),
      const SizedBox(height: 16),
      Text(l.belowMinTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      Text(l.belowMinBody(yen(_readBill ?? 0), name, yen(min)), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
      const SizedBox(height: 12),
      Text(l.belowMinNote, textAlign: TextAlign.center, style: const TextStyle(color: T.mute)),
      const SizedBox(height: 28),
      OutlinedButton(onPressed: () => setState(() { _photo = null; _step = _Step.bill; }), child: Text(l.belowMinRetake)),
      const SizedBox(height: 8),
      ElevatedButton(onPressed: () async {
        try { await ref.read(scanServiceProvider).cancelStarted(_visit!.visitId); } catch (_) {}
        if (mounted) context.go('/home');
      }, child: Text(l.done)),
    ]);
  }

  Widget _row(String a, String b, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(a, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500)),
          Text(b, style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w700, fontSize: bold ? 20 : 16, color: bold ? T.orange : null)),
        ]),
      );
}

class _ErrorCard extends StatelessWidget {
  final String message, retry;
  final VoidCallback onRetry;
  final String? useCoupon;
  final VoidCallback onCoupon;
  final String? verifyPhone;
  final VoidCallback? onVerifyPhone;
  const _ErrorCard({required this.message, required this.retry, required this.onRetry, this.useCoupon, required this.onCoupon, this.verifyPhone, this.onVerifyPhone});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.block, size: 64, color: T.red),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 24),
          if (useCoupon != null) ...[ElevatedButton(onPressed: onCoupon, child: Text(useCoupon!)), const SizedBox(height: 8)],
          if (verifyPhone != null) ...[ElevatedButton(key: const Key('verifyPhoneBtn'), onPressed: onVerifyPhone, child: Text(verifyPhone!)), const SizedBox(height: 8)],
          OutlinedButton(onPressed: onRetry, child: Text(retry)),
        ]),
      );
}

import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/errors.dart';
import '../../core/jst.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/location_service.dart';
import '../../services/notification_service.dart';
import '../../services/paywall_service.dart';
import '../paywall/paywall_page.dart';
import '../../services/providers.dart';
import 'cashier_page.dart';

enum _Step {
  precheck,
  qr,
  found,
  bill,
  amount,
  noBill,
  reading,
  unreadable,
  belowMin
}

/// Full-screen scan flow. Blueprint 3.1 (pre-check), 3.3 (QR), 3.4 (bill), 3.5 (result).
/// The camera for QR only opens after the server confirms every pre-check.
class ScanFlow extends ConsumerStatefulWidget {
  final String? restaurantId;
  final String? couponId;
  const ScanFlow({super.key, this.restaurantId, this.couponId});
  @override
  ConsumerState<ScanFlow> createState() => _ScanFlowState();
}

class _ScanFlowState extends ConsumerState<ScanFlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _line = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2200))
    ..repeat(reverse: true);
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
  bool _noBill = false;
  bool _agreed = false;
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
    _line.dispose();
    _cam?.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _fail(Object e) {
    if (!mounted) return;
    if (e is AppError && e.code == 'SUBSCRIPTION_REQUIRED') {
      // Not a subscriber: leave the scan screen and show the paywall (again, even after "Not now" earlier).
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
      openPaywall(ref.read);
      return;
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
        user = await ref
            .read(userProvider.future)
            .timeout(const Duration(seconds: 3));
      } catch (_) {}
    }
    if (!mounted) return;
    if (user != null && !user.subscribed)
      return _fail(AppError('SUBSCRIPTION_REQUIRED'));

    // 2. location permission and service
    final st = await LocationService.status(request: true);
    if (!mounted) return;
    if (st != LocStatus.ok) {
      setState(() => _locStatus = st);
      return;
    }
    setState(() => _locStatus = LocStatus.ok);

    // 3. fresh GPS fix (accuracy <= 30 m, no mock)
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
    final all =
        ref.read(restaurantsProvider).valueOrNull ?? const <Restaurant>[];
    if (_rid == null) {
      final near = all
          .where((r) =>
              LocationService.distance(_lat, _lng, r.lat, r.lng) <= r.radiusM)
          .toList();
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
      await ref
          .read(scanServiceProvider)
          .checkEligibility(_rid!, _lat, _lng, _acc, couponId: widget.couponId);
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
    if (uri == null ||
        uri.scheme != 'tabetai' ||
        uri.host != 'r' ||
        uri.pathSegments.isEmpty) {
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
          rid: _rid!,
          qrToken: token,
          lat: _lat,
          lng: _lng,
          acc: _acc,
          deviceId: id,
          couponId: widget.couponId);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _step = _Step.found;
      });
    } catch (e) {
      _handled = false;
      _fail(e);
    }
  }

  // ---- Bill photo: live camera only, no gallery anywhere ----
  Future<void> _openBillCamera() async {
    if (_cam != null && _cam!.value.isInitialized) {
      setState(() {
        _photo = null;
        _step = _Step.bill;
      });
      return;
    }
    setState(() => _busy = true);
    try {
      final cams = await availableCameras();
      final back = cams.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => cams.first);
      _cam = CameraController(back, ResolutionPreset.high, enableAudio: false);
      await _cam!.initialize();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _photo = null;
        _step = _Step.bill;
      });
    } catch (e) {
      _fail(e);
    }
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
    if (amount == null ||
        amount <= 0 ||
        (_photo == null && !_noBill) ||
        _visit == null) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _step = _Step.reading;
    });
    try {
      final res = await ref
          .read(scanServiceProvider)
          .submitBill(_visit!.visitId, _photo, amount, noBill: _noBill);
      if (!mounted) return;
      context.pushReplacement('/cashier',
          extra: CashierArgs(
              visitId: _visit!.visitId,
              result: res,
              restaurantName:
                  _rest?.name(ref.read(localeProvider).languageCode) ?? '',
              percent: _visit!.percent,
              noBill: _noBill,
              coupon: widget.couponId != null));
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
      if (mounted)
        setState(() => _step = _noBill ? _Step.noBill : _Step.amount);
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
          TextButton(
              onPressed: () => Navigator.pop(c, false), child: Text(l.back)),
          TextButton(
              onPressed: () => Navigator.pop(c, true), child: Text(l.cancel)),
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
    final dark =
        _step == _Step.qr || _step == _Step.bill || _step == _Step.reading;
    final stepNo = switch (_step) {
      _Step.precheck || _Step.qr || _Step.found => 0,
      _Step.bill => 1,
      _ => 2
    };
    final closeStyle = _step == _Step.precheck || _step == _Step.qr;
    Future<void> back() async {
      switch (_step) {
        case _Step.bill:
          setState(() => _step = _Step.found);
        case _Step.unreadable:
          setState(() => _step = _Step.found);
        case _Step.noBill:
          setState(() {
            _noBill = false;
            _step = _Step.found;
          });
        case _Step.amount:
          setState(() {
            _photo = null;
            _step = _Step.bill;
          });
        default:
          if (await _confirmExit() && context.mounted) context.pop();
      }
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_step == _Step.reading) return;
        await back();
      },
      child: Scaffold(
        backgroundColor: dark ? const Color(0xFF161214) : T.bg,
        body: SafeArea(
          child: Column(children: [
            if (_step != _Step.reading)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(children: [
                  InkWell(
                    key: const Key('scanBack'),
                    onTap: back,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                          color: dark
                              ? Colors.white.withValues(alpha: .15)
                              : Colors.white,
                          shape: BoxShape.circle),
                      child: Icon(closeStyle ? Icons.close : Icons.arrow_back,
                          size: 20, color: dark ? Colors.white : T.ink),
                    ),
                  ),
                  Expanded(
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < 3; i++)
                            Container(
                              width: i == stepNo ? 22 : 8,
                              height: 8,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                  color: i <= stepNo &&
                                          i != stepNo &&
                                          stepNo > 0
                                      ? T.pink
                                      : (i == stepNo
                                          ? T.pink
                                          : (dark ? Colors.white24 : T.dotOff)),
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
                _Step.found => _buildFound(l),
                _Step.bill => _buildBill(l),
                _Step.amount => _buildAmount(l),
                _Step.noBill => _buildNoBill(l),
                _Step.unreadable => _buildUnreadable(l),
                _Step.reading => _buildReading(l),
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
          Text(l.locTitle,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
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
            child: Text(
                _locStatus == LocStatus.denied ? l.locAllow : l.openSettings),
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
              Expanded(
                  child: Text(r.name(lang),
                      style: const TextStyle(fontWeight: FontWeight.w700))),
              Text(
                  '${LocationService.distance(_lat, _lng, r.lat, r.lng).round()} m'),
            ]),
          ),
      ]);
    }
    if (_error != null) {
      return _ErrorCard(
          message: _error!,
          retry: l.retry,
          onRetry: () {
            _rid = widget.restaurantId;
            _precheck();
          },
          useCoupon: _canOfferCoupon() ? l.useMyCoupon : null,
          onCoupon: _offerCoupon,
          verifyPhone: _needsPhone ? l.verifyPhoneRow : null,
          onVerifyPhone: () => context.push('/verify-phone'));
    }
    Widget dot(int i, String t) => ListTile(
          leading: i < _progress
              ? const Icon(Icons.check_circle, color: T.green)
              : (i == _progress
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.circle_outlined)),
          title: Text(t),
        );
    return ListView(padding: const EdgeInsets.all(24), children: [
      dot(0, l.checkLocation),
      dot(1, l.checkDay),
      dot(2, l.checkRestaurant)
    ]);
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
            top: top
                ? const BorderSide(color: Colors.white, width: 3)
                : BorderSide.none,
            bottom: top
                ? BorderSide.none
                : const BorderSide(color: Colors.white, width: 3),
            left: left
                ? const BorderSide(color: Colors.white, width: 3)
                : BorderSide.none,
            right: left
                ? BorderSide.none
                : const BorderSide(color: Colors.white, width: 3),
          ),
          borderRadius: BorderRadius.only(
            topLeft: top && left ? const Radius.circular(14) : Radius.zero,
            topRight: top && !left ? const Radius.circular(14) : Radius.zero,
            bottomLeft: !top && left ? const Radius.circular(14) : Radius.zero,
            bottomRight:
                !top && !left ? const Radius.circular(14) : Radius.zero,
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
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: MobileScanner(onDetect: _onQr)),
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
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.scanQrTitle,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -.5)),
            const SizedBox(height: 6),
            Text(_error ?? (widget.couponId != null ? l.scanQrCouponSub(_rest?.name(ref.read(localeProvider).languageCode) ?? '') : l.scanQrSub),
                style: const TextStyle(color: Color(0xFFC9BDC4), fontSize: 13)),
          ]),
        ),
        Positioned.fill(
          child: Center(
            child: SizedBox(
              width: 290,
              height: 290,
              child: AnimatedBuilder(
                animation: _line,
                builder: (_, __) => Align(
                    alignment: Alignment(0, -.85 + 1.7 * _line.value),
                    child: const _GlowLine()),
              ),
            ),
          ),
        ),
        if (_busy) const Center(child: CircularProgressIndicator()),
      ]);

  Widget _buildFound(AppLocalizations l) {
    final lang = ref.read(localeProvider).languageCode;
    final r = _rest;
    final pct = _visit?.percent ?? r?.percent ?? 0;
    final sub = r == null
        ? ''
        : [r.category, if (lang != 'ja' && r.nameJa.isNotEmpty) r.nameJa]
            .where((e) => e.isNotEmpty)
            .join(' · ');
    return Column(children: [
      Expanded(
        child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
                child: Text(l.scanFoundTitle,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -.5)),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x14E8197A),
                        blurRadius: 20,
                        offset: Offset(0, 6))
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 130,
                        width: double.infinity,
                        child: (r == null || r.photo.isEmpty)
                            ? Container(color: T.pinkDim)
                            : Image.network(r.photo,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    Container(color: T.pinkDim)),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r?.name(lang) ?? '',
                                  style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -.3)),
                              if (sub.isNotEmpty)
                                Text(sub,
                                    style: const TextStyle(
                                        fontSize: 13, color: T.muted)),
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                decoration: BoxDecoration(
                                    color: const Color(0xFFFFE6F1),
                                    borderRadius: BorderRadius.circular(16)),
                                child: Row(children: [
                                  Text('$pct%',
                                      style: const TextStyle(
                                          fontSize: 34,
                                          fontWeight: FontWeight.w900,
                                          color: T.pink,
                                          letterSpacing: -1)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(l.scanOffToday,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 13)),
                                          Text(l.scanTakeBillHint,
                                              style: const TextStyle(
                                                  fontSize: 13,
                                                  color: T.muted)),
                                        ]),
                                  ),
                                ]),
                              ),
                            ]),
                      ),
                    ]),
              ),
            ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            key: const Key('takeBillPhoto'),
            onPressed: _busy
                ? null
                : () {
                    _noBill = false;
                    _openBillCamera();
                  },
            style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                elevation: 6,
                shadowColor: const Color(0x66E8197A)),
            child: _busy
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : Text(l.scanTakeBill,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16)),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            key: const Key('noBillBtn'),
            onPressed: _busy ? null : _goNoBill,
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: T.ink,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16))),
            child: Text(l.scanNoBill,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ),
        ),
      ),
    ]);
  }

  Widget _buildReading(AppLocalizations l) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 290,
            height: 160,
            decoration: BoxDecoration(
                color: const Color(0xFFFDFCF8),
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(color: Colors.black54, blurRadius: 24)
                ]),
            clipBehavior: Clip.antiAlias,
            child: Stack(fit: StackFit.expand, children: [
              if (_photo != null)
                Image.file(_photo!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox()),
              AnimatedBuilder(
                animation: _line,
                builder: (_, __) => Align(
                    alignment: Alignment(0, -1 + 2 * _line.value),
                    child: const _GlowLine()),
              ),
            ]),
          ),
          const SizedBox(height: 28),
          Text(l.readingTitle,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(l.readingSub,
              style: const TextStyle(color: Color(0xFFC9BDC4), fontSize: 13)),
        ]),
      );

  Widget _buildBill(AppLocalizations l) {
    if (_cam == null || !_cam!.value.isInitialized)
      return const Center(child: CircularProgressIndicator());
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.billTitle,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.5)),
          const SizedBox(height: 6),
          Text(l.billHint,
              style: const TextStyle(
                  color: Color(0xFFC9BDC4), fontSize: 13, height: 1.35)),
        ]),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: Stack(fit: StackFit.expand, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _photo == null
                  ? FittedBox(
                      fit: BoxFit.cover,
                      clipBehavior: Clip.hardEdge,
                      child: SizedBox(
                          width: _cam!.value.previewSize?.height ?? 1,
                          height: _cam!.value.previewSize?.width ?? 1,
                          child: CameraPreview(_cam!)))
                  : Image.file(_photo!, fit: BoxFit.cover),
            ),
            _corner(Alignment.topLeft),
            _corner(Alignment.topRight),
            _corner(Alignment.bottomLeft),
            _corner(Alignment.bottomRight),
          ]),
        ),
      ),
      if (_photo == null)
        Stack(alignment: Alignment.center, children: [
          Center(
            child: GestureDetector(
              key: const Key('shutter'),
              onTap: _take,
              child: Container(
                width: 76,
                height: 76,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: T.pink, width: 4)),
                child: Container(
                    decoration: const BoxDecoration(
                        color: Colors.white, shape: BoxShape.circle)),
              ),
            ),
          ),
          Positioned(
            right: 24,
            child: InkWell(
              key: const Key('noBillPill'),
              onTap: _goNoBill,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .15),
                    borderRadius: BorderRadius.circular(20)),
                child: Text(l.billNoBillBtn,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14)),
              ),
            ),
          ),
        ])
      else
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            Expanded(
                child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                        minimumSize: const Size(0, 52)),
                    onPressed: () => setState(() => _photo = null),
                    child: Text(l.retake))),
            const SizedBox(width: 12),
            Expanded(
                child: ElevatedButton(
                    onPressed: _usePhoto,
                    style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 52)),
                    child: Text(l.usePhoto))),
          ]),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.lock_outline, size: 14, color: Color(0xFFC9BDC4)),
          const SizedBox(width: 8),
          Expanded(
              child: Text(l.billLive,
                  style: const TextStyle(
                      color: Color(0xFFC9BDC4), fontSize: 12, height: 1.35))),
        ]),
      ),
    ]);
  }

  Widget _buildAmount(AppLocalizations l) {
    final amount =
        int.tryParse(_amount.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final pct = _visit?.percent ?? 0;
    final saved = (amount * pct / 100).floor();
    final min = _rest?.minPurchase; // display only; the server decides
    final today = jstNow();
    final date =
        '${today.month.toString().padLeft(2, '0')}/${today.day.toString().padLeft(2, '0')}/${today.year}';
    Widget label(String t) => Text(t,
        style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: T.muted,
            letterSpacing: 1));
    return Column(children: [
      Expanded(
        child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Text(l.chkTitle,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -.5)),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [T.pink, T.pinkLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x4DE8197A),
                        blurRadius: 20,
                        offset: Offset(0, 6))
                  ],
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.youPay.toUpperCase(),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1)),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(yen(amount - saved),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 52,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1.5)),
                      ),
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(20)),
                          child: Text('${l.billBefore} ${yen(amount)}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20)),
                          child: Text('−$pct% · ${l.youSave} ${yen(saved)}',
                              style: const TextStyle(
                                  color: T.pink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12)),
                        ),
                      ]),
                    ]),
              ),
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                        width: 100,
                        height: 70,
                        child: _photo == null
                            ? Container(color: T.pinkDim)
                            : Image.file(_photo!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    Container(color: T.pinkDim))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                                color: const Color(0xFFE4F6EC),
                                borderRadius: BorderRadius.circular(10)),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.check_rounded,
                                  size: 13, color: T.green),
                              const SizedBox(width: 4),
                              Text(l.chkPhoto,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: T.green)),
                            ]),
                          ),
                          const SizedBox(height: 6),
                          Text(l.chkPhotoHint,
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  color: T.muted,
                                  height: 1.35)),
                          const SizedBox(height: 4),
                          InkWell(
                            key: const Key('retakePhoto'),
                            onTap: () => setState(() {
                              _photo = null;
                              _step = _Step.bill;
                            }),
                            child: Text(l.retakePhoto,
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: T.pink)),
                          ),
                        ]),
                  ),
                ]),
              ),
              Container(
                padding: const EdgeInsets.all(18),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label(l.chkTotal),
                      const SizedBox(height: 6),
                      Row(children: [
                        const Text('¥ ',
                            style: TextStyle(
                                fontSize: 34, fontWeight: FontWeight.w900)),
                        Expanded(
                          child: TextField(
                            key: const Key('billAmount'),
                            controller: _amount,
                            keyboardType: TextInputType.number,
                            autofocus: true,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                                hintText: '0',
                                border: InputBorder.none,
                                isCollapsed: true,
                                filled: false),
                            style: const TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1),
                          ),
                        ),
                      ]),
                    ]),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label(l.chkDate),
                      const SizedBox(height: 4),
                      Row(children: [
                        Expanded(
                            child: Text(date,
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900))),
                        const Icon(Icons.calendar_today_outlined, size: 22),
                      ]),
                    ]),
              ),
              if (min != null && amount > 0 && amount < min)
                AppCard(
                    child: Row(children: [
                  const Icon(Icons.warning_amber_rounded, color: T.red),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(l.belowMinWarn(yen(min)),
                          style: const TextStyle(
                              color: T.red, fontWeight: FontWeight.w600))),
                ])),
              if (_error != null)
                Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(_error!, style: const TextStyle(color: T.red))),
            ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            key: const Key('confirmBill'),
            onPressed: amount > 0 && !_busy ? _confirm : null,
            style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18))),
            child: Text((widget.couponId != null ? l.confirmApplyCoupon(pct) : l.confirmApply(pct)),
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ),
        ),
      ),
    ]);
  }

  Widget _buildUnreadable(AppLocalizations l) {
    Widget bullet(String t) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(
                padding: EdgeInsets.only(top: 7),
                child: Icon(Icons.circle, size: 5, color: Color(0xFF8A4B00))),
            const SizedBox(width: 10),
            Expanded(
                child: Text(t,
                    style: const TextStyle(
                        fontSize: 14, color: Color(0xFF8A4B00), height: 1.3))),
          ]),
        );
    return Column(children: [
      Expanded(
        child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
                child: Text(l.unrTitle,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -.5)),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                decoration: BoxDecoration(
                    color: const Color(0xFFF5E1D8),
                    borderRadius: BorderRadius.circular(20)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.unrWhen,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: Color(0xFF8A4B00))),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.only(left: 24),
                        child: Column(children: [
                          bullet(l.unrB1),
                          bullet(l.unrB2),
                          bullet(l.unrB3)
                        ]),
                      ),
                    ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
                child: Text(l.unrBody,
                    style: const TextStyle(
                        fontSize: 14, color: T.muted, height: 1.45)),
              ),
            ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            key: const Key('unrRetake'),
            onPressed: () => setState(() {
              _photo = null;
              _step = _Step.bill;
            }),
            style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                elevation: 6,
                shadowColor: const Color(0x66E8197A)),
            child: Text(l.retakePhoto,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            key: const Key('unrManual'),
            onPressed: () => setState(() => _step = _Step.amount),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: T.ink,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16))),
            child: Text(l.unrManual,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ),
        ),
      ),
    ]);
  }

  void _goNoBill() => setState(() {
        _noBill = true;
        _agreed = false;
        _amount.clear();
        _step = _Step.noBill;
      });

  Widget _buildNoBill(AppLocalizations l) {
    final amount =
        int.tryParse(_amount.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final pct = _visit?.percent ?? 0;
    final today = jstNow();
    final date =
        '${today.month.toString().padLeft(2, '0')}/${today.day.toString().padLeft(2, '0')}/${today.year}';
    Widget label(String t) => Text(t,
        style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: T.muted,
            letterSpacing: 1));
    return Column(children: [
      Expanded(
        child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                child: Text(l.nbTitle2,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -.5)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
                child: Text.rich(TextSpan(
                    style: const TextStyle(
                        fontSize: 13, color: T.muted, height: 1.4),
                    children: [
                      TextSpan(text: l.nbSub1),
                      TextSpan(
                          text: l.nbSub2,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      TextSpan(text: l.nbSub3),
                    ])),
              ),
              Container(
                padding: const EdgeInsets.all(18),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label(l.chkTotal),
                      const SizedBox(height: 6),
                      Row(children: [
                        const Text('¥ ',
                            style: TextStyle(
                                fontSize: 34, fontWeight: FontWeight.w900)),
                        Expanded(
                          child: TextField(
                            key: const Key('noBillAmount'),
                            controller: _amount,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                                hintText: '0',
                                border: InputBorder.none,
                                isCollapsed: true,
                                filled: false),
                            style: const TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1),
                          ),
                        ),
                      ]),
                    ]),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label(l.chkDate),
                      const SizedBox(height: 4),
                      Row(children: [
                        Expanded(
                            child: Text(date,
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900))),
                        const Icon(Icons.calendar_today_outlined, size: 22),
                      ]),
                    ]),
              ),
              InkWell(
                key: const Key('noBillAgree'),
                onTap: () => setState(() => _agreed = !_agreed),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20)),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                            _agreed
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                            color: _agreed ? T.pink : T.ink,
                            size: 26),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text(l.nbConfirm,
                                style: const TextStyle(
                                    fontSize: 14, height: 1.4))),
                      ]),
                ),
              ),
              if (amount > 10000)
                Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(l.errNoBillTooHigh, key: const Key('noBillTooHigh'), style: const TextStyle(color: T.red))),
              if (_error != null)
                Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(_error!, style: const TextStyle(color: T.red))),
            ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            key: const Key('confirmNoBill'),
            onPressed: amount > 0 && amount <= 10000 && _agreed && !_busy ? _confirm : null,
            style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18))),
            child: Text((widget.couponId != null ? l.confirmApplyCoupon(pct) : l.confirmApply(pct)),
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ),
        ),
      ),
    ]);
  }

  Widget _buildBelowMin(AppLocalizations l) {
    final name = _rest?.name(ref.read(localeProvider).languageCode) ?? '';
    final min = _rest?.minPurchase ?? 1000;
    return ListView(padding: const EdgeInsets.all(24), children: [
      const SizedBox(height: 24),
      const Icon(Icons.info_outline_rounded, size: 72, color: T.orange),
      const SizedBox(height: 16),
      Text(l.belowMinTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      Text(l.belowMinBody(yen(_readBill ?? 0), name, yen(min)),
          textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
      const SizedBox(height: 12),
      Text(l.belowMinNote,
          textAlign: TextAlign.center, style: const TextStyle(color: T.mute)),
      const SizedBox(height: 28),
      OutlinedButton(
          onPressed: () => setState(() {
                _photo = null;
                _step = _Step.bill;
              }),
          child: Text(l.belowMinRetake)),
      const SizedBox(height: 8),
      ElevatedButton(
          onPressed: () async {
            try {
              await ref
                  .read(scanServiceProvider)
                  .cancelStarted(_visit!.visitId);
            } catch (_) {}
            if (mounted) context.go('/home');
          },
          child: Text(l.done)),
    ]);
  }
}

class _ErrorCard extends StatelessWidget {
  final String message, retry;
  final VoidCallback onRetry;
  final String? useCoupon;
  final VoidCallback onCoupon;
  final String? verifyPhone;
  final VoidCallback? onVerifyPhone;
  const _ErrorCard(
      {required this.message,
      required this.retry,
      required this.onRetry,
      this.useCoupon,
      required this.onCoupon,
      this.verifyPhone,
      this.onVerifyPhone});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.block, size: 64, color: T.red),
          const SizedBox(height: 16),
          Text(message,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 24),
          if (useCoupon != null) ...[
            ElevatedButton(onPressed: onCoupon, child: Text(useCoupon!)),
            const SizedBox(height: 8)
          ],
          if (verifyPhone != null) ...[
            ElevatedButton(
                key: const Key('verifyPhoneBtn'),
                onPressed: onVerifyPhone,
                child: Text(verifyPhone!)),
            const SizedBox(height: 8)
          ],
          OutlinedButton(onPressed: onRetry, child: Text(retry)),
        ]),
      );
}

class _GlowLine extends StatelessWidget {
  const _GlowLine();
  @override
  Widget build(BuildContext context) => Container(
        height: 3,
        decoration: BoxDecoration(
          color: T.pink,
          borderRadius: BorderRadius.circular(2),
          boxShadow: const [
            BoxShadow(color: Color(0xCCE8197A), blurRadius: 14, spreadRadius: 2)
          ],
        ),
      );
}

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/errors.dart';
import '../../core/hours.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';
import 'restaurant_form.dart';

/// Owner application (blueprint 7.1). The restaurant stays hidden until an admin approves it.
class RegisterRestaurantPage extends ConsumerStatefulWidget {
  const RegisterRestaurantPage({super.key});
  @override
  ConsumerState<RegisterRestaurantPage> createState() => _RegisterRestaurantPageState();
}

class _RegisterRestaurantPageState extends ConsumerState<RegisterRestaurantPage> {
  final _d = RestaurantDraft();
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  String? _error;
  String? _rid; // set once the server created it, so a retry does not register twice

  @override
  void dispose() {
    _d.dispose();
    super.dispose();
  }

  static const _draftKey = 'restaurant_draft';

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_draftKey);
      if (raw == null || !mounted) return;
      final m = jsonDecode(raw) as Map<String, dynamic>;
      setState(() {
        _d.nameJa.text = (m['nameJa'] ?? '') as String;
        _d.nameEn.text = (m['nameEn'] ?? '') as String;
        _d.address.text = (m['address'] ?? '') as String;
        _d.phone.text = (m['phone'] ?? '') as String;
        final cat = m['category'] as String?;
        if (cat != null && restaurantCategories.contains(cat)) _d.category = cat;
        _d.lat = (m['lat'] as num?)?.toDouble();
        _d.lng = (m['lng'] as num?)?.toDouble();
        _d.radius = ((m['radius'] ?? 100) as num).toDouble().clamp(50, 150);
        if (m['hours'] is Map) _d.hours = hoursFromMap(Map<String, dynamic>.from(m['hours'] as Map));
        _d.percent = ((m['percent'] ?? _d.percent) as num).toInt();
        _d.days = {for (final x in (m['days'] as List? ?? const [])) (x as num).toInt()};
        _d.minPurchase = ((m['minPurchase'] ?? _d.minPurchase) as num).toInt();
        _d.ownerRole = (m['ownerRole'] ?? 'owner') as String;
        _d.businessName.text = (m['businessName'] ?? '') as String;
        _d.corporateNumber.text = (m['corporateNumber'] ?? '') as String;
        _confirmOwner = m['confirmOwner'] == true;
        _step = ((m['step'] ?? 0) as num).toInt().clamp(0, 6);
      });
    } catch (_) {}
  }

  Future<void> _saveDraftAndLeave() async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          _draftKey,
          jsonEncode({
            'step': _step,
            'nameJa': _d.nameJa.text,
            'nameEn': _d.nameEn.text,
            'address': _d.address.text,
            'phone': _d.phone.text,
            'category': _d.category,
            'lat': _d.lat,
            'lng': _d.lng,
            'radius': _d.radius,
            'hours': hoursToMap(_d.hours),
            'percent': _d.percent,
            'days': _d.days.toList(),
            'minPurchase': _d.minPurchase,
            'ownerRole': _d.ownerRole,
            'businessName': _d.businessName.text,
            'corporateNumber': _d.corporateNumber.text,
            'confirmOwner': _confirmOwner,
          }));
    } catch (_) {}
    messenger.showSnackBar(SnackBar(content: Text(l.draftSaved)));
    router.canPop() ? router.pop() : router.go('/owner');
  }

  Future<void> _clearDraft() async {
    try {
      await (await SharedPreferences.getInstance()).remove(_draftKey);
    } catch (_) {}
  }

  int _step = 0;
  bool _confirmOwner = false;
  bool _agree = false;

  String? _stepProblem(AppLocalizations l, int step) {
    switch (step) {
      case 1:
        return _form.currentState?.validate() == false ? l.nameRequired : null;
      case 2:
        return _d.lat == null ? l.locationNeeded : null;
      case 3:
        if (!hasOpenDay(_d.hours)) return l.secHours;
        if (_d.days.length != 2) return l.twoDaysNeeded;
        return null;
      case 5:
        if (_d.businessName.text.trim().isEmpty) return l.bizNameNeeded;
        final c = _d.corporateNumber.text.trim();
        if (c.isNotEmpty && !RegExp(r'^\d{13}$').hasMatch(c)) return l.corpInvalid;
        if (_d.license == null) return l.licenseNeeded;
        if (!_confirmOwner) return l.ownershipNeeded;
        return null;
      case 6:
        return _agree ? null : l.agreeNeeded;
    }
    return null;
  }

  void _next() {
    final l = AppLocalizations.of(context)!;
    final p = _stepProblem(l, _step);
    setState(() => _error = p);
    if (p != null) return;
    if (_step < 6) setState(() => _step++);
  }

  void _back() {
    if (_step == 0) {
      context.canPop() ? context.pop() : context.go('/owner');
    } else {
      setState(() {
        _step--;
        _error = null;
      });
    }
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context)!;
    for (final s in [1, 2, 3, 5, 6]) {
      final p = _stepProblem(l, s);
      if (p != null) {
        setState(() {
          _error = p;
          if (s != 6) _step = s;
        });
        return;
      }
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final svc = ref.read(ownerServiceProvider);
    try {
      _rid ??= await svc.registerRestaurant(_d.toRegisterData());
      final urls = <String>[..._d.photoUrls];
      for (final f in List.of(_d.newPhotos)) {
        urls.add(await svc.uploadPhoto(_rid!, f));
        _d.newPhotos.remove(f);
      }
      _d.photoUrls = urls;
      final path = await svc.uploadLicense(_rid!, _d.license!);
      await svc.updateRestaurant(_rid!, {'photos': urls, 'licensePath': path, ..._d.toOwnershipUpdate()});
      unawaited(_clearDraft());
      ref.invalidate(ownerRestaurantIdProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.applicationSent)));
      context.go('/owner');
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e is AppError ? e : AppError('GENERIC')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _summary(String title, int step, List<String> lines) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              for (final t in lines) Text(t, style: const TextStyle(color: T.muted, fontSize: 13)),
            ]),
          ),
          TextButton(key: Key('edit_$step'), onPressed: () => setState(() => _step = step), child: Text(AppLocalizations.of(context)!.editLink)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    void ch() => setState(() {});
    final names = [l.stAccount7, l.stRestaurant7, l.stLocation7, l.stHoursDisc7, l.stPhotos7, l.stOwnership7, l.stReview7];
    final user = ref.watch(userProvider).valueOrNull;
    final dayNames = [l.days_0, l.days_1, l.days_2, l.days_3, l.days_4, l.days_5, l.days_6];
    final body = switch (_step) {
      0 => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [T.pink, T.pinkLight], begin: Alignment(-.34, -.94), end: Alignment(.34, .94)),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.raHeadline, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -.5, height: 1.2)),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final c in [l.raChip1, l.raChip2, l.raChip3])
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .22), borderRadius: BorderRadius.circular(14)),
                    child: Text(c, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
              ]),
            ]),
          ),
          const SizedBox(height: 14),
          Text(l.regIntro, style: const TextStyle(color: T.muted)),
          sectionTitle(l.stAccount7),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user?.name ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(user?.email ?? '', style: const TextStyle(color: T.muted)),
              const SizedBox(height: 6),
              Text(l.regAccountSub, style: const TextStyle(color: T.muted, fontSize: 12)),
            ]),
          ),
        ]),
      1 => InfoSection(d: _d, onChanged: ch),
      2 => LocationSection(d: _d, onChanged: ch),
      3 => Column(children: [HoursSection(d: _d, onChanged: ch), DiscountSection(d: _d, onChanged: ch)]),
      4 => PhotosSection(d: _d, onChanged: ch),
      5 => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sectionTitle(l.stOwnership7),
          DropdownButtonFormField<String>(
            key: const Key('ownerRole'),
            initialValue: _d.ownerRole,
            decoration: InputDecoration(labelText: l.roleLabel),
            items: [
              DropdownMenuItem(value: 'owner', child: Text(l.roleOwner)),
              DropdownMenuItem(value: 'manager', child: Text(l.roleManager)),
              DropdownMenuItem(value: 'representative', child: Text(l.roleRep)),
            ],
            onChanged: (v) => setState(() => _d.ownerRole = v!),
          ),
          const SizedBox(height: 12),
          TextFormField(key: const Key('businessName'), controller: _d.businessName, decoration: InputDecoration(labelText: l.bizNameLabel)),
          const SizedBox(height: 12),
          TextFormField(key: const Key('corporateNumber'), controller: _d.corporateNumber, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l.corpLabel)),
          LicenseSection(d: _d, onChanged: ch),
          const SizedBox(height: 8),
          Text(l.ownershipHint, style: const TextStyle(color: T.muted, fontSize: 12)),
          CheckboxListTile(
            key: const Key('confirmOwner'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _confirmOwner,
            onChanged: (v) => setState(() => _confirmOwner = v ?? false),
            title: Text(l.ownershipConfirm, style: const TextStyle(fontSize: 14)),
          ),
        ]),
      _ => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sectionTitle(l.stReview7),
          _summary(l.stRestaurant7, 1, [_d.nameJa.text, _d.nameEn.text, _d.address.text]),
          _summary(l.stLocation7, 2, [if (_d.lat != null) '${_d.lat!.toStringAsFixed(5)}, ${_d.lng!.toStringAsFixed(5)}']),
          _summary(l.stHoursDisc7, 3, ['${_d.percent}% · ${(_d.days.toList()..sort()).map((i) => dayNames[i]).join(', ')}']),
          _summary(l.stPhotos7, 4, ['${_d.photoCount}']),
          _summary(l.stOwnership7, 5, [if (_d.license != null) l.licenseAdded]),
          CheckboxListTile(
            key: const Key('agree'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _agree,
            onChanged: (v) => setState(() => _agree = v ?? false),
            title: Text(l.agreeAll, style: const TextStyle(fontSize: 13)),
          ),
          Wrap(children: [
            TextButton(key: const Key('readTerms'), onPressed: () => context.push('/terms'), child: Text(l.terms)),
            TextButton(key: const Key('readPrivacy'), onPressed: () => context.push('/privacy'), child: Text(l.privacyPolicy)),
            TextButton(key: const Key('readPartner'), onPressed: () => context.push('/partner-agreement'), child: Text(l.partnerTitle)),
          ]),
        ]),
    };
    return Scaffold(
      backgroundColor: T.bg,
      appBar: AppBar(
        leading: BackButton(onPressed: _back),
        title: Text(l.regTitle, style: const TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [
            Expanded(child: Text(names[_step], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20))),
            Text(l.regStepOf(_step + 1), style: const TextStyle(color: T.muted, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: (_step + 1) / 7, minHeight: 6, color: T.pink, backgroundColor: T.track),
          ),
          body,
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(_error!, key: const Key('regError'), style: const TextStyle(color: Colors.red))),
          const SizedBox(height: 16),
          if (_step < 6)
            ElevatedButton(key: const Key('regNext'), onPressed: _next, child: Text(l.regNext))
          else
            ElevatedButton(key: const Key('submitApplication'), onPressed: _busy ? null : _submit, child: Text(l.submitApplication)),
          TextButton(key: const Key('saveLater'), onPressed: _busy ? null : _saveDraftAndLeave, child: Text(l.draftSave)),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }
}

/// Edit the public profile of an existing restaurant (not the discount: that has its own rule).
class EditRestaurantPage extends ConsumerStatefulWidget {
  final String rid;
  const EditRestaurantPage({super.key, required this.rid});
  @override
  ConsumerState<EditRestaurantPage> createState() => _EditRestaurantPageState();
}

class _EditRestaurantPageState extends ConsumerState<EditRestaurantPage> {
  final _d = RestaurantDraft();
  final _form = GlobalKey<FormState>();
  bool _loaded = false;
  bool _busy = false;

  @override
  void dispose() {
    _d.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context)!;
    if (!_form.currentState!.validate()) return;
    if (!hasOpenDay(_d.hours)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.secHours)));
      return;
    }
    setState(() => _busy = true);
    final svc = ref.read(ownerServiceProvider);
    try {
      final urls = [..._d.photoUrls];
      for (final f in _d.newPhotos) {
        urls.add(await svc.uploadPhoto(widget.rid, f));
      }
      await svc.updateRestaurant(widget.rid, {..._d.toProfileUpdate(), 'photos': urls});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.profileSaved)));
      context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final r = ref.watch(restaurantProvider(widget.rid)).valueOrNull;
    if (r == null) return PageScaffold(title: l.restProfile, child: const Center(child: CircularProgressIndicator()));
    if (!_loaded) {
      _loaded = true;
      _d.load(r);
    }
    void ch() => setState(() {});
    return PageScaffold(
      title: l.restProfile,
      child: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          InfoSection(d: _d, onChanged: ch),
          LocationSection(d: _d, onChanged: ch),
          HoursSection(d: _d, onChanged: ch),
          PhotosSection(d: _d, onChanged: ch),
          const SizedBox(height: 16),
          ElevatedButton(key: const Key('saveRestaurant'), onPressed: _busy ? null : _save, child: Text(l.save)),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }
}

String statusBanner(AppLocalizations l, Restaurant r) => switch (r.status) {
      'pending' => l.statusPending,
      'rejected' => l.statusRejected,
      'paused' => l.statusPaused,
      'suspended' => l.statusSuspended,
      _ => '',
    };

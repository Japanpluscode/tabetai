import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/errors.dart';
import '../../core/hours.dart';
import '../../core/theme.dart';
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

  String? _problem(AppLocalizations l) {
    if (_d.lat == null) return l.locationNeeded;
    if (!hasOpenDay(_d.hours)) return l.secHours;
    if (_d.days.length != 2) return l.twoDaysNeeded;
    if (_d.license == null) return l.licenseNeeded;
    return null;
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context)!;
    final okForm = _form.currentState!.validate();
    final p = _problem(l);
    setState(() => _error = p);
    if (!okForm || p != null) return;
    setState(() => _busy = true);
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
      await svc.updateRestaurant(_rid!, {'photos': urls, 'licensePath': path});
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    void ch() => setState(() {});
    return Scaffold(
      backgroundColor: T.bg,
      appBar: AppBar(title: Text(l.regTitle, style: const TextStyle(fontWeight: FontWeight.w900))),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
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
          InfoSection(d: _d, onChanged: ch),
          LocationSection(d: _d, onChanged: ch),
          HoursSection(d: _d, onChanged: ch),
          DiscountSection(d: _d, onChanged: ch),
          PhotosSection(d: _d, onChanged: ch, withLicense: true),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(_error!, key: const Key('regError'), style: const TextStyle(color: Colors.red))),
          const SizedBox(height: 16),
          ElevatedButton(key: const Key('submitApplication'), onPressed: _busy ? null : _submit, child: Text(l.submitApplication)),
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
    if (r == null) return Scaffold(appBar: AppBar(title: Text(l.restProfile)), body: const Center(child: CircularProgressIndicator()));
    if (!_loaded) {
      _loaded = true;
      _d.load(r);
    }
    void ch() => setState(() {});
    return Scaffold(
      appBar: AppBar(title: Text(l.restProfile)),
      body: Form(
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

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors.dart';
import '../../core/hours.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';

/// Categories are stored as these English labels.
const restaurantCategories = ['Ramen', 'Sushi', 'Yakiniku', 'Tempura', 'Izakaya', 'Soba & Udon', 'Tonkatsu', 'Okonomiyaki', 'Cafe', 'Other'];
const maxPhotos = 6;
const _cuisineJa = {
  'Ramen': 'ラーメン', 'Sushi': '寿司', 'Yakiniku': '焼肉', 'Tempura': '天ぷら', 'Izakaya': '居酒屋', 'Soba & Udon': 'そば・うどん',
  'Tonkatsu': 'とんかつ', 'Okonomiyaki': 'お好み焼き', 'Cafe': 'カフェ', 'Other': 'その他',
};

/// Cuisine name in the app language (stored values are the English names).
String cuisineLabel(BuildContext context, String c) {
  final key = c == 'Udon / Soba' ? 'Soba & Udon' : c;
  return Localizations.localeOf(context).languageCode == 'ja' ? (_cuisineJa[key] ?? key) : key;
}

/// Everything the registration and profile forms edit.
class RestaurantDraft {
  final nameJa = TextEditingController();
  final nameEn = TextEditingController();
  final address = TextEditingController();
  final phone = TextEditingController();
  String category = restaurantCategories.first;
  double? lat, lng;
  double radius = 50;
  List<DayHours> hours = defaultHours();
  int percent = 20;
  Set<int> days = {};
  int minPurchase = 1000;
  List<String> photoUrls = []; // already uploaded
  List<File> newPhotos = [];
  File? license;
  String ownerRole = 'owner';
  final businessName = TextEditingController();
  final corporateNumber = TextEditingController();
  // Application form (new)
  List<String> cuisines = [];
  int priceRange = 2;
  final website = TextEditingController();
  final description = TextEditingController();
  final postal = TextEditingController();
  final prefecture = TextEditingController();
  final city = TextEditingController();
  final street = TextEditingController();
  final building = TextEditingController();
  final station = TextEditingController();
  bool pinConfirmed = false, discAck = false;
  int? d1, d2;
  int p1 = 20, p2 = 20;
  File? hero, logo;
  List<File> more = [];

  /// Address as one line, from the parts the application asks for.
  String get fullAddress => [prefecture.text, city.text, street.text, building.text].map((e) => e.trim()).where((e) => e.isNotEmpty).join(' ');
  Map<int, int> get dayPercents => {if (d1 != null) d1!: p1, if (d2 != null) d2!: p2};

  int get photoCount => photoUrls.length + newPhotos.length;

  void load(Restaurant r) {
    nameJa.text = r.nameJa;
    nameEn.text = r.nameEn;
    address.text = r.address;
    phone.text = r.phone;
    category = restaurantCategories.contains(r.category) ? r.category : (r.category == 'Udon / Soba' ? 'Soba & Udon' : restaurantCategories.last);
    lat = r.lat;
    lng = r.lng;
    radius = r.radiusM.clamp(30, 100).toDouble();
    hours = hoursFromMap(r.hours);
    photoUrls = [...r.photos];
    cuisines = [...r.cuisines];
    priceRange = r.priceRange;
    website.text = r.website;
    description.text = r.description;
  }

  Map<String, dynamic> toRegisterData() {
    final dp = dayPercents;
    final dayList = dp.keys.toList()..sort();
    return {
      'nameJa': nameJa.text.trim(),
      'nameEn': nameEn.text.trim(),
      'category': cuisines.isEmpty ? category : cuisines.first,
      'cuisines': cuisines,
      'priceRange': priceRange,
      'address': fullAddress,
      'phone': phone.text.trim(),
      'website': website.text.trim(),
      'description': description.text.trim(),
      'postalCode': postal.text.trim(),
      'prefecture': prefecture.text.trim(),
      'city': city.text.trim(),
      'street': street.text.trim(),
      'building': building.text.trim(),
      'station': station.text.trim(),
      'pinConfirmed': pinConfirmed,
      'lat': lat,
      'lng': lng,
      'radiusM': radius.round(),
      'hours': hoursToMap(hours),
      'dayPercents': {for (final e in dp.entries) '${e.key}': e.value},
      'days': dayList,
      'minPurchase': minPurchase,
    };
  }

  Map<String, dynamic> toOwnershipUpdate() => {
        'ownerRole': ownerRole,
        'businessName': businessName.text.trim(),
        if (corporateNumber.text.trim().isNotEmpty) 'corporateNumber': corporateNumber.text.trim(),
      };

  Map<String, dynamic> toProfileUpdate() => {
        'nameJa': nameJa.text.trim(),
        'nameEn': nameEn.text.trim(),
        'category': category,
        'address': address.text.trim(),
        'phone': phone.text.trim(),
        'lat': lat,
        'lng': lng,
        'radiusM': radius.round(),
        'hours': hoursToMap(hours),
        if (cuisines.isNotEmpty) 'cuisines': cuisines,
        'priceRange': priceRange,
        'website': website.text.trim(),
        'description': description.text.trim(),
      };

  void dispose() {
    nameJa.dispose();
    nameEn.dispose();
    address.dispose();
    phone.dispose();
    businessName.dispose();
    corporateNumber.dispose();
    for (final c in [website, description, postal, prefecture, city, street, building, station]) {
      c.dispose();
    }
  }
}

String categoryLabel(BuildContext context, String c) => cuisineLabel(context, c);

Widget sectionTitle(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 22, 0, 10),
    child: Row(children: [
      Container(width: 4, height: 18, decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 10),
      Text(t, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, letterSpacing: -.2)),
    ]));

class InfoSection extends StatelessWidget {
  final RestaurantDraft d;
  final VoidCallback onChanged;
  const InfoSection({super.key, required this.d, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    InputDecoration dec(String t) => InputDecoration(labelText: t, border: const OutlineInputBorder());
    String? req(String? v) => (v ?? '').trim().isEmpty ? l.nameRequired : null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      sectionTitle(l.secInfo),
      TextFormField(key: const Key('nameJa'), controller: d.nameJa, decoration: dec(l.nameJaLabel), validator: req),
      const SizedBox(height: 12),
      TextFormField(key: const Key('nameEn'), controller: d.nameEn, decoration: dec(l.nameEnLabel)),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        key: const Key('category'),
        initialValue: d.category,
        decoration: dec(l.categoryLabel),
        items: [for (final c in restaurantCategories) DropdownMenuItem(value: c, child: Text(categoryLabel(context, c)))],
        onChanged: (v) {
          d.category = v!;
          onChanged();
        },
      ),
      const SizedBox(height: 12),
      TextFormField(key: const Key('address'), controller: d.address, decoration: dec(l.addressLabel), validator: req),
      const SizedBox(height: 12),
      TextFormField(key: const Key('shopPhone'), controller: d.phone, keyboardType: TextInputType.phone, decoration: dec(l.phoneShopLabel)),
    ]);
  }
}

class LocationSection extends ConsumerStatefulWidget {
  final RestaurantDraft d;
  final VoidCallback onChanged;
  const LocationSection({super.key, required this.d, required this.onChanged});
  @override
  ConsumerState<LocationSection> createState() => _LocationSectionState();
}

class _LocationSectionState extends ConsumerState<LocationSection> {
  bool _busy = false;
  String? _error;

  Future<void> _use() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final p = await ref.read(locationFixProvider)();
      widget.d.lat = p.lat;
      widget.d.lng = p.lng;
      widget.onChanged();
    } catch (e) {
      if (mounted) _error = errorText(context, e);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final d = widget.d;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      sectionTitle(l.secLocation),
      OutlinedButton.icon(key: const Key('useLocation'), onPressed: _busy ? null : _use, icon: const Icon(Icons.my_location), label: Text(l.useMyLocation)),
      if (d.lat != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text('${l.locationSet}: ${d.lat!.toStringAsFixed(5)}, ${d.lng!.toStringAsFixed(5)}', key: const Key('locationText'), style: const TextStyle(color: T.green, fontWeight: FontWeight.w700))),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: const TextStyle(color: T.red))),
      const SizedBox(height: 8),
      Text('${l.radiusLabel}: ${d.radius.round()}'),
      Slider(key: const Key('radius'), value: d.radius, min: 50, max: 150, divisions: 10, onChanged: (v) {
        d.radius = v;
        widget.onChanged();
      }),
    ]);
  }
}

class HoursSection extends StatelessWidget {
  final RestaurantDraft d;
  final VoidCallback onChanged;
  final Set<int> lockedDays; // discount days: they cannot be closed
  const HoursSection({super.key, required this.d, required this.onChanged, this.lockedDays = const {}});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final names = [l.days_0, l.days_1, l.days_2, l.days_3, l.days_4, l.days_5, l.days_6];
    Future<void> pickTime(DayHours h, bool from) async {
      final t = await showTimePicker(context: context, initialTime: from ? h.from : h.to);
      if (t == null) return;
      from ? h.from = t : h.to = t;
      onChanged();
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      sectionTitle(l.secHours),
      for (var i = 0; i < 7; i++)
        Row(children: [
          SizedBox(width: 44, child: Text(names[i], style: const TextStyle(fontWeight: FontWeight.w700))),
          Switch(key: Key('open_$i'), value: d.hours[i].open, activeThumbColor: T.orange, onChanged: lockedDays.contains(i) ? null : (v) {
            d.hours[i].open = v;
            onChanged();
          }),
          if (d.hours[i].open) ...[
            TextButton(key: Key('from_$i'), onPressed: () => pickTime(d.hours[i], true), child: Text(fmtTime(d.hours[i].from))),
            const Text('–'),
            TextButton(key: Key('to_$i'), onPressed: () => pickTime(d.hours[i], false), child: Text(fmtTime(d.hours[i].to))),
          ] else
            Text(l.closedDay, style: const TextStyle(color: T.mute)),
        ]),
      if (lockedDays.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.hoursLockedNote, key: const Key('hoursLocked'), style: const TextStyle(color: T.mute, fontSize: 12.5))),
    ]);
  }
}

class PhotosSection extends ConsumerWidget {
  final RestaurantDraft d;
  final VoidCallback onChanged;
  final bool withLicense;
  const PhotosSection({super.key, required this.d, required this.onChanged, this.withLicense = false});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final picker = ref.read(photoPickerProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      sectionTitle(l.secPhotos),
      Text(l.coverPhoto, style: const TextStyle(color: T.mute, fontSize: 12)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final u in d.photoUrls)
          _Thumb(child: Image.network(u, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image)), onRemove: () {
            d.photoUrls.remove(u);
            onChanged();
          }),
        for (final f in d.newPhotos)
          _Thumb(child: Image.file(f, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image)), onRemove: () {
            d.newPhotos.remove(f);
            onChanged();
          }),
        if (d.photoCount < maxPhotos)
          InkWell(
            key: const Key('addPhoto'),
            onTap: () async {
              final f = await picker.pick();
              if (f != null) {
                d.newPhotos.add(f);
                onChanged();
              }
            },
            child: Container(width: 80, height: 80, decoration: BoxDecoration(border: Border.all(color: T.mute), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.add_a_photo_outlined)),
          ),
      ]),
      if (withLicense) LicenseSection(d: d, onChanged: onChanged),
    ]);
  }
}

class LicenseSection extends ConsumerWidget {
  final RestaurantDraft d;
  final VoidCallback onChanged;
  const LicenseSection({super.key, required this.d, required this.onChanged});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final picker = ref.read(photoPickerProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      sectionTitle(l.secLicense),
      Text(l.licenseHint, style: const TextStyle(color: T.mute, fontSize: 12)),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        key: const Key('addLicense'),
        icon: Icon(d.license == null ? Icons.upload_file : Icons.check_circle, color: d.license == null ? null : T.green),
        label: Text(d.license == null ? l.addPhoto : l.licenseAdded),
        onPressed: () async {
          final f = await picker.pick();
          if (f != null) {
            d.license = f;
            onChanged();
          }
        },
      ),
    ]);
  }
}

class _Thumb extends StatelessWidget {
  final Widget child;
  final VoidCallback onRemove;
  const _Thumb({required this.child, required this.onRemove});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 80,
        height: 80,
        child: Stack(fit: StackFit.expand, children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: child),
          Positioned(right: 0, top: 0, child: InkWell(onTap: onRemove, child: const CircleAvatar(radius: 11, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 14, color: Colors.white)))),
        ]),
      );
}

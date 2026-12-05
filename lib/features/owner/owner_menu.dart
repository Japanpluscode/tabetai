import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors.dart';
import '../../core/labels.dart';
import '../../core/demo.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owner_models.dart';
import '../../services/providers.dart';
import 'app_widgets.dart';
import 'owner_upgrade.dart';

/// Free plan: up to 6 dishes (blueprint B10).
const freeDishLimit = 6;

/// A pastel tile with the dish photo, or a food emoji of its category when there is no photo.
class DishTile extends StatelessWidget {
  final OwnerDish dish;
  final double size;
  const DishTile(this.dish, {super.key, this.size = 76});
  @override
  Widget build(BuildContext context) {
    final (emoji, bg) = switch (dish.category) {
      'starter' => ('🥟', const Color(0xFFE6F2DC)),
      'dessert' => ('🍨', const Color(0xFFFCE3EC)),
      'drinks' => ('🥤', const Color(0xFFDDEFF6)),
      _ => ('🍜', const Color(0xFFFCE6D8)),
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: size,
        height: size,
        color: bg,
        alignment: Alignment.center,
        child: dish.photo.isNotEmpty
            ? Image.network(dish.photo, width: size, height: size, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Text(emoji, style: const TextStyle(fontSize: 34)))
            : Text(emoji, style: const TextStyle(fontSize: 34)),
      ),
    );
  }
}

class OwnerMenuTab extends ConsumerWidget {
  final String rid;
  const OwnerMenuTab({super.key, required this.rid});

  Future<void> _add(BuildContext context, WidgetRef ref, List<OwnerDish> dishes, String plan) async {
    final l = AppLocalizations.of(context)!;
    if (plan == 'free' && !(demoActive && rid == demoRid) && dishes.length >= freeDishLimit) {
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(l.dishLimitTitle),
          content: Text(l.dishLimitBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: Text(l.done)),
            TextButton(
              key: const Key('limitUpgrade'),
              onPressed: () {
                Navigator.pop(c);
                showUpgradeSheet(context);
              },
              child: Text(l.mnGetPremium),
            ),
          ],
        ),
      );
      return;
    }
    if (!context.mounted) return;
    await showDishSheet(context, ref, rid, null, dishes.length);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    // Watched (not read) so the plan is loaded before the owner taps Add.
    final plan = ref.watch(restaurantProvider(rid)).valueOrNull?.plan ?? 'free';
    return ref.watch(ownerDishesProvider(rid)).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => EmptyState(icon: Icons.error_outline, text: l.errGeneric, action: l.retry, onAction: () => ref.invalidate(ownerDishesProvider(rid))),
          data: (dishes) {
            final left = freeDishLimit - dishes.length;
            return ListView(padding: const EdgeInsets.all(16), children: [
              const SizedBox(height: 4),
              Text(l.ownerMenu, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.5)),
              const SizedBox(height: 4),
              Text(l.mnSub, style: const TextStyle(color: T.rMut, fontSize: 13.5)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                child: plan == 'free'
                    ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Row(children: [
                          Expanded(child: Text(l.mnFreePlan, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
                          Text(l.mnDishesUsed(dishes.length, freeDishLimit), key: const Key('dishCount'), style: const TextStyle(color: T.rMut, fontSize: 13)),
                        ]),
                        const SizedBox(height: 10),
                        ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: (dishes.length / freeDishLimit).clamp(0.0, 1.0), minHeight: 8, color: T.pink, backgroundColor: T.track)),
                        const SizedBox(height: 8),
                        Text(left <= 0 ? l.mnFull : (left == 1 ? l.mnLeft('1') : l.mnLeftMany('$left')), style: const TextStyle(color: T.rMut, fontSize: 13)),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 46,
                          child: TextButton(
                            key: const Key('menuGetPremium'),
                            style: TextButton.styleFrom(backgroundColor: T.bg, foregroundColor: T.ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                            onPressed: () => showUpgradeSheet(context),
                            child: Text(l.mnGetPremium),
                          ),
                        ),
                      ])
                    : Row(children: [
                        Expanded(child: Text(l.mnPremiumPlan, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
                        Text(l.mnNoLimit('${dishes.length}'), key: const Key('dishCount'), style: const TextStyle(color: T.rMut, fontSize: 13)),
                      ]),
              ),
              const SizedBox(height: 12),
              if (dishes.isEmpty)
                Padding(padding: const EdgeInsets.symmetric(vertical: 32), child: EmptyState(icon: Icons.restaurant_menu, text: l.addedDishFirst))
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                  child: Column(children: [
                    for (var i = 0; i < dishes.length; i++)
                      InkWell(
                        key: Key('dish_${dishes[i].id}'),
                        onTap: () => showDishSheet(context, ref, rid, dishes[i], dishes.length),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: T.rLine))),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Expanded(
                              child: Opacity(
                                opacity: dishes[i].hidden ? .5 : 1,
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(dishes[i].name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                                  if (dishes[i].description.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 3), child: Text(dishes[i].description, style: const TextStyle(color: T.rMut, fontSize: 13.5, height: 1.3))),
                                  const SizedBox(height: 6),
                                  if (dishes[i].price > 0) Text(yen(dishes[i].price), style: const TextStyle(color: T.pink, fontWeight: FontWeight.w900, fontSize: 16)),
                                  const SizedBox(height: 6),
                                  StatusPill(menuCategoryLabel(l, dishes[i].category), fg: T.rMut, bg: T.card2),
                                ]),
                              ),
                            ),
                            const SizedBox(width: 12),
                            DishTile(dishes[i]),
                          ]),
                        ),
                      ),
                  ]),
                ),
              const SizedBox(height: 12),
              SizedBox(
                height: 54,
                child: ElevatedButton.icon(
                  key: const Key('addDish'),
                  style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  onPressed: () => _add(context, ref, dishes, plan),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l.addDish),
                ),
              ),
              const SizedBox(height: 8),
            ]);
          },
        );
  }
}

/// Add (dish == null) or edit a dish.
Future<void> showDishSheet(BuildContext context, WidgetRef ref, String rid, OwnerDish? dish, int count) =>
    showOwnerSheet<void>(context, (_) => DishForm(rid: rid, dish: dish, order: count));

class DishForm extends ConsumerStatefulWidget {
  final String rid;
  final OwnerDish? dish;
  final int order;
  const DishForm({super.key, required this.rid, this.dish, required this.order});
  @override
  ConsumerState<DishForm> createState() => _DishFormState();
}

class _DishFormState extends ConsumerState<DishForm> {
  late final _name = TextEditingController(text: widget.dish?.name ?? '');
  late final _price = TextEditingController(text: widget.dish == null ? '' : '${widget.dish!.price}');
  late final _desc = TextEditingController(text: widget.dish?.description ?? '');
  late String _cat = widget.dish?.category ?? 'main';
  late final bool _hidden = widget.dish?.hidden ?? false;
  dynamic _photo; // File picked now
  bool _busy = false, _tried = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _desc.dispose();
    super.dispose();
  }

  String? _nameErr(AppLocalizations l) => _name.text.trim().isEmpty ? l.nameRequired : null;
  // Price is optional: empty = no price shown.
  String? _priceErr(AppLocalizations l) {
    final t = _price.text.trim();
    if (t.isEmpty) return null;
    final n = int.tryParse(t);
    return n == null || n < 0 ? l.errGeneric : null;
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context)!;
    setState(() => _tried = true);
    if (_nameErr(l) != null || _priceErr(l) != null) return;
    setState(() => _busy = true);
    final svc = ref.read(ownerServiceProvider);
    final name = _name.text.trim();
    final price = int.tryParse(_price.text.trim()) ?? 0;
    try {
      String? photo;
      if (_photo != null) photo = await svc.uploadPhoto(widget.rid, _photo);
      if (widget.dish == null) {
        await svc.addDish(widget.rid, name, price, widget.order, description: _desc.text.trim(), category: _cat, photo: photo ?? '');
      } else {
        await svc.updateDish(widget.rid, widget.dish!.id, name: name, price: price, hidden: _hidden, description: _desc.text.trim(), category: _cat, photo: photo);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
      }
    }
  }

  Future<void> _remove() async {
    setState(() => _busy = true);
    try {
      await ref.read(ownerServiceProvider).deleteDish(widget.rid, widget.dish!.id);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final picker = ref.read(photoPickerProvider);
    final existing = widget.dish?.photo ?? '';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SheetTitle(widget.dish == null ? l.addDish : l.editDish),
      DashedBox(
        boxKey: const Key('dishPhoto'),
        height: 150,
        onTap: () async {
          final f = await picker.pick();
          if (f != null) setState(() => _photo = f);
        },
        child: _photo != null
            ? ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.file(_photo, fit: BoxFit.cover, width: double.infinity, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image, color: T.pink))))
            : existing.isNotEmpty
                ? ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.network(existing, fit: BoxFit.cover, width: double.infinity, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image, color: T.pink))))
                : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.add_rounded, color: T.rMut, size: 26),
                    const SizedBox(height: 4),
                    Text(l.dsAddPhoto, style: const TextStyle(fontWeight: FontWeight.w900, color: T.rMut, fontSize: 14)),
                  ]),
      ),
      const SizedBox(height: 16),
      AField(fieldKey: const Key('dishName'), label: l.dsName2, hint: l.dsNameHint, controller: _name, onChanged: (_) => setState(() {}), error: _tried ? _nameErr(l) : null),
      Padding(padding: const EdgeInsets.only(bottom: 7), child: Text(l.dsCategory, style: const TextStyle(fontSize: 12, color: T.rMut, fontWeight: FontWeight.w800))),
      Row(children: [
        for (final c in const ['main', 'starter', 'dessert', 'drinks'])
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: c == 'drinks' ? 0 : 8),
              child: InkWell(
                key: Key('dishCat_$c'),
                borderRadius: BorderRadius.circular(18),
                onTap: () => setState(() => _cat = c),
                child: Container(
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: _cat == c ? T.pink : T.bg, borderRadius: BorderRadius.circular(18)),
                  child: Text(menuCategoryLabel(l, c), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: _cat == c ? Colors.white : T.rMut)),
                ),
              ),
            ),
          ),
      ]),
      const SizedBox(height: 14),
      AField(fieldKey: const Key('dishDesc'), label: l.dsDescLabel, hint: l.dsDescHint, controller: _desc, maxLines: 3),
      AField(fieldKey: const Key('dishPrice'), label: l.dishPrice, hint: l.dsPriceHint, controller: _price, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), error: _tried ? _priceErr(l) : null),
      SheetButtons(
        secondary: widget.dish == null ? l.cancel : l.dsRemove,
        secondaryKey: Key(widget.dish == null ? 'dishCancel' : 'dishRemove'),
        secondaryDanger: widget.dish != null,
        onSecondary: _busy ? null : (widget.dish == null ? () => Navigator.pop(context) : _remove),
        primary: l.dsSave,
        primaryKey: const Key('saveDish'),
        busy: _busy,
        onPrimary: _save,
      ),
    ]);
  }
}

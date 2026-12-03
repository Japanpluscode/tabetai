import 'package:flutter/material.dart';
import '../../core/labels.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owner_models.dart';
import '../../services/providers.dart';

/// Free plan: up to 6 dishes (blueprint B10).
const freeDishLimit = 6;

class OwnerMenuTab extends ConsumerWidget {
  final String rid;
  const OwnerMenuTab({super.key, required this.rid});

  Future<void> _add(BuildContext context, WidgetRef ref, List<OwnerDish> dishes, String plan) async {
    final l = AppLocalizations.of(context)!;
    if (plan == 'free' && dishes.length >= freeDishLimit) {
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(l.dishLimitTitle),
          content: Text(l.dishLimitBody),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(l.done))],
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
          data: (dishes) => Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: FloatingActionButton.extended(
              key: const Key('addDish'),
              onPressed: () => _add(context, ref, dishes, plan),
              icon: const Icon(Icons.add),
              label: Text(l.addDish),
            ),
            body: dishes.isEmpty
                ? EmptyState(icon: Icons.restaurant_menu, text: l.addedDishFirst)
                : ReorderableListView.builder(
                    header: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.ownerMenu, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.5)),
                        if (plan == 'free') ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Expanded(child: Text(l.mnDishesUsed(dishes.length, freeDishLimit), style: const TextStyle(fontWeight: FontWeight.w800))),
                                Text(l.mnGetPremium, style: const TextStyle(color: T.pink, fontWeight: FontWeight.w800, fontSize: 12)),
                              ]),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(value: (dishes.length / freeDishLimit).clamp(0.0, 1.0), minHeight: 5, color: T.pink, backgroundColor: T.track),
                              ),
                            ]),
                          ),
                        ],
                      ]),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    itemCount: dishes.length,
                    onReorder: (o, n) => ref.read(ownerServiceProvider).reorderDishes(rid, reorderedIds([for (final d in dishes) d.id], o, n)),
                    itemBuilder: (c, i) {
                      final d = dishes[i];
                      return AppCard(
                        key: ValueKey(d.id),
                        onTap: () => showDishSheet(context, ref, rid, d, dishes.length),
                        child: Row(children: [
                          Expanded(child: Text(d.name, style: TextStyle(fontWeight: FontWeight.w700, color: d.hidden ? T.mute : T.ink, decoration: d.hidden ? TextDecoration.lineThrough : null))),
                          Text(yen(d.price)),
                          const SizedBox(width: 8),
                          const Icon(Icons.drag_handle, color: T.mute),
                        ]),
                      );
                    },
                  ),
          ),
        );
  }
}

/// Add (dish == null) or edit a dish.
Future<void> showDishSheet(BuildContext context, WidgetRef ref, String rid, OwnerDish? dish, int count) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => UncontrolledProviderScope(
      container: ProviderScope.containerOf(context),
      child: DishForm(rid: rid, dish: dish, order: count),
    ),
  );
}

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
  late bool _hidden = widget.dish?.hidden ?? false;
  final _form = GlobalKey<FormState>();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final svc = ref.read(ownerServiceProvider);
    final name = _name.text.trim();
    final price = int.parse(_price.text.trim());
    try {
      if (widget.dish == null) {
        await svc.addDish(widget.rid, name, price, widget.order, description: _desc.text.trim(), category: _cat);
      } else {
        await svc.updateDish(widget.rid, widget.dish!.id, name: name, price: price, hidden: _hidden, description: _desc.text.trim(), category: _cat);
      }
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
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _form,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.dish == null ? l.addDish : l.editDish, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('dishName'),
            controller: _name,
            decoration: InputDecoration(labelText: l.dishName, border: const OutlineInputBorder()),
            validator: (v) => (v ?? '').trim().isEmpty ? l.nameRequired : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('dishPrice'),
            controller: _price,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l.dishPrice, border: const OutlineInputBorder()),
            validator: (v) {
              final n = int.tryParse((v ?? '').trim());
              return n == null || n <= 0 ? l.errGeneric : null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('dishDesc'),
            controller: _desc,
            maxLength: 120,
            decoration: InputDecoration(labelText: l.dishDescription, border: const OutlineInputBorder()),
          ),
          Wrap(spacing: 8, children: [
            for (final c in const ['main', 'starter', 'dessert', 'drinks'])
              ChoiceChip(
                key: Key('dishCat_$c'),
                label: Text(menuCategoryLabel(l, c)),
                selected: _cat == c,
                selectedColor: T.pinkL,
                onSelected: (_) => setState(() => _cat = c),
              ),
          ]),
          if (widget.dish != null) SwitchListTile(key: const Key('dishHidden'), title: Text(l.dishHidden), value: _hidden, activeThumbColor: T.orange, onChanged: (v) => setState(() => _hidden = v)),
          const SizedBox(height: 8),
          ElevatedButton(key: const Key('saveDish'), onPressed: _busy ? null : _save, child: Text(l.save)),
        ]),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/errors.dart';
import '../../core/jst.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';

const discountPercents = [15, 18, 20, 22, 25];
const minPurchaseOptions = [500, 1000];
const _weekOrder = [1, 2, 3, 4, 5, 6, 0]; // Mon..Sun (0 = Sunday)

/// When a change would start, until when it can be scheduled, and when the lock after it ends. Mirrors the server rule:
/// the 1st of next month, or later while the last change is still locked (2 months after it started).
class DiscountDates {
  final DateTime start, lastSchedule, lockedUntil;
  final DateTime? since;
  final bool pending;
  const DiscountDates(this.start, this.lastSchedule, this.lockedUntil, this.since, this.pending);

  factory DiscountDates.of(Restaurant r, DateTime jstNow) {
    DateTime first(DateTime d, int add) => DateTime(d.year, d.month + add, 1);
    DateTime start;
    final pe = r.pendingChange?['effectiveOn'];
    if (pe is String && pe.length == 10) {
      start = DateTime.parse(pe);
    } else {
      final nextMonth = first(jstNow, 1);
      final base = r.lastChangeAt;
      final lockEnd = base == null ? nextMonth : first(toJst(base), 2);
      start = lockEnd.isAfter(nextMonth) ? lockEnd : nextMonth;
    }
    final since = r.discountSince;
    return DiscountDates(start, start.subtract(const Duration(days: 1)), first(start, 2), since == null ? null : toJst(since), r.pendingChange != null);
  }
}

class OwnerDiscountTab extends ConsumerStatefulWidget {
  final String rid;
  const OwnerDiscountTab({super.key, required this.rid});
  @override
  ConsumerState<OwnerDiscountTab> createState() => _OwnerDiscountTabState();
}

class _OwnerDiscountTabState extends ConsumerState<OwnerDiscountTab> {
  bool _editing = false, _busy = false;
  int? _d1, _d2;
  int _p1 = 20, _p2 = 20;

  void _startEdit(Restaurant r) {
    final src = r.pendingChange != null
        ? [for (final d in (r.pendingChange!['days'] as List? ?? const [])) (d as num).toInt()]
        : r.discountDays;
    final days = [...src]..sort();
    int pct(int d) {
      final pc = r.pendingChange;
      final v = pc != null ? ((pc['dayPercents'] as Map?)?['$d'] ?? pc['percent']) : r.percentOn(d);
      final n = (v as num?)?.toInt() ?? 20;
      return discountPercents.contains(n) ? n : 20;
    }

    setState(() {
      _editing = true;
      _d1 = days.isNotEmpty ? days[0] : null;
      _d2 = days.length > 1 ? days[1] : null;
      _p1 = _d1 == null ? 20 : pct(_d1!);
      _p2 = _d2 == null ? 20 : pct(_d2!);
    });
  }

  Map<int, int> get _picked => {_d1!: _p1, _d2!: _p2};

  bool _changed(Restaurant r) {
    if (_d1 == null || _d2 == null) return false;
    final cur = {for (final d in r.discountDays) d: r.percentOn(d)};
    final mine = _picked;
    if (cur.length != mine.length) return true;
    return mine.entries.any((e) => cur[e.key] != e.value);
  }

  Future<void> _confirm(Restaurant r, DiscountDates dd) async {
    final l = AppLocalizations.of(context)!;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _ConfirmSheet(picked: _picked, dd: dd),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final date = await ref.read(ownerServiceProvider).scheduleDiscountChange(widget.rid, _picked, r.minPurchase);
      if (mounted) {
        setState(() => _editing = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.changeScheduled(date))));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancelChange() async {
    final l = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      await ref.read(ownerServiceProvider).cancelDiscountChange(widget.rid);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.dc2Cancelled)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final r = ref.watch(restaurantProvider(widget.rid)).valueOrNull;
    if (r == null) return const Center(child: CircularProgressIndicator());
    final now = jstNow();
    final dd = DiscountDates.of(r, now);
    String fmt(DateTime d) => DateFormat.MMMd(lang).format(d);
    final today = DateTime(now.year, now.month, now.day);
    final inDays = dd.start.difference(today).inDays;
    final when = inDays <= 0 ? l.dc2WhenToday : inDays == 1 ? l.dc2WhenTomorrow : l.dc2WhenDays(inDays);
    final curDays = [...r.discountDays]..sort();

    Widget card(Widget child, {bool highlight = false}) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: highlight ? Border.all(color: T.pink, width: 1.5) : null),
          child: child,
        );
    Widget head(String t, String? s, {Color? color}) => Row(children: [
          Expanded(child: Text(t, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: color))),
          if (s != null) Text(s, style: const TextStyle(color: T.rMut, fontSize: 12.5)),
        ]);
    Widget tiles(List<(int, int)> items, {bool pink = false}) => Row(children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: pink ? T.pinkL : T.bg, borderRadius: BorderRadius.circular(16)),
                child: Column(children: [
                  Text(dayNames(l, [items[i].$1]).toUpperCase(), style: const TextStyle(fontSize: 12, color: T.rMut, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  const SizedBox(height: 2),
                  Text('${items[i].$2}%', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: T.pink, letterSpacing: -1)),
                ]),
              ),
            ),
          ],
        ]);
    Widget infoBox(IconData ic, Widget text, {bool warn = false}) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: warn ? T.warnL : T.pinkL, borderRadius: BorderRadius.circular(14)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 2), child: Icon(ic, size: 15, color: warn ? T.warn : T.pink)),
            const SizedBox(width: 10),
            Expanded(child: text),
          ]),
        );
    TextSpan bold(String s, Color base, Color strong) {
      final parts = s.split('**');
      return TextSpan(children: [for (var i = 0; i < parts.length; i++) TextSpan(text: parts[i], style: TextStyle(color: i.isOdd ? strong : base, fontWeight: i.isOdd ? FontWeight.w900 : FontWeight.w500))]);
    }

    final current = card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      head(l.dc2Current, dd.since == null ? null : l.dc2Since(fmt(dd.since!))),
      const SizedBox(height: 14),
      tiles([for (final d in curDays) (d, r.percentOn(d))]),
    ]));

    Widget daysRow(int n) {
      final mine = n == 1 ? _d1 : _d2, other = n == 1 ? _d2 : _d1;
      final pct = n == 1 ? _p1 : _p2;
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.dc2Day(n), style: const TextStyle(fontSize: 13, color: T.rMut, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Row(children: [
          for (final d in _weekOrder)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: d == _weekOrder.last ? 0 : 6),
                child: InkWell(
                  key: Key('dcDay${n}_$d'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: d == other ? null : () => setState(() => n == 1 ? _d1 = d : _d2 = d),
                  child: Container(
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: mine == d ? T.pink : (d == other ? Colors.transparent : T.bg), borderRadius: BorderRadius.circular(10)),
                    child: Text(dayNames(l, [d]), style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: mine == d ? Colors.white : (d == other ? T.dotOff : T.rMut))),
                  ),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          for (final p in discountPercents)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: p == discountPercents.last ? 0 : 6),
                child: InkWell(
                  key: Key('dcPct${n}_$p'),
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => n == 1 ? _p1 = p : _p2 = p),
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: pct == p ? T.pink : T.bg, borderRadius: BorderRadius.circular(14)),
                    child: Text('$p%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: pct == p ? Colors.white : T.rMut)),
                  ),
                ),
              ),
            ),
        ]),
      ]);
    }

    final List<Widget> middle;
    if (_editing) {
      final ready = _d1 != null && _d2 != null;
      final names = ready ? dayNames(l, [_d1!, _d2!]) : '';
      middle = [
        card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          head(l.dc2New, l.dc2Starts(fmt(dd.start))),
          const SizedBox(height: 12),
          daysRow(1),
          const SizedBox(height: 14),
          daysRow(2),
          if (ready) ...[
            const SizedBox(height: 14),
            Text.rich(
              bold(l.dc2Preview(_p1, names.split(', ').first, _p2, names.split(', ').last, fmt(dd.start)), T.rMut, T.ink),
              key: const Key('dcPreview'),
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
          ],
          const SizedBox(height: 12),
          infoBox(Icons.lock_outline_rounded, Text(l.dc2Lock(fmt(dd.start), fmt(dd.lockedUntil)), style: const TextStyle(color: T.warn, fontSize: 13, fontWeight: FontWeight.w600, height: 1.35)), warn: true),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  key: const Key('dcCancelEdit'),
                  style: ElevatedButton.styleFrom(backgroundColor: T.bg, foregroundColor: T.ink, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  onPressed: _busy ? null : () => setState(() => _editing = false),
                  child: Text(l.cancel),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  key: const Key('dcReview'),
                  style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  onPressed: _busy || !ready || !_changed(r) ? null : () => _confirm(r, dd),
                  child: Text(l.dc2Review),
                ),
              ),
            ),
          ]),
        ])),
      ];
    } else if (dd.pending) {
      final pc = r.pendingChange!;
      final pdays = [for (final d in (pc['days'] as List? ?? const [])) (d as num).toInt()]..sort();
      middle = [
        card(
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            head(l.dc2Scheduled, l.dc2Starts(fmt(dd.start)), color: T.pink),
            const SizedBox(height: 12),
            tiles([for (final d in pdays) (d, ((((pc['dayPercents'] as Map?)?['$d']) ?? pc['percent']) as num).toInt())], pink: true),
            const SizedBox(height: 12),
            Text(l.dc2SchedMsg(fmt(dd.lastSchedule), fmt(dd.start), fmt(dd.lockedUntil)), style: const TextStyle(color: T.rMut, fontSize: 13, height: 1.4)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    key: const Key('dcCancelChange'),
                    style: ElevatedButton.styleFrom(backgroundColor: T.pinkL, foregroundColor: T.error, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                    onPressed: _busy ? null : _cancelChange,
                    child: Text(l.dc2CancelChange),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    key: const Key('dcEdit'),
                    style: OutlinedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: T.ink, side: const BorderSide(color: T.border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                    onPressed: _busy ? null : () => _startEdit(r),
                    child: Text(l.dc2Edit),
                  ),
                ),
              ),
            ]),
          ]),
          highlight: true,
        ),
      ];
    } else {
      middle = [
        card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          head(l.dc2NextTitle, null),
          const SizedBox(height: 12),
          infoBox(Icons.event_outlined, Text.rich(bold(l.dc2NextMsg(fmt(dd.start), when, fmt(dd.lastSchedule)), T.pink, T.pink), style: const TextStyle(fontSize: 13.5, height: 1.4))),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              key: const Key('dcChange'),
              style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              onPressed: _busy ? null : () => _startEdit(r),
              child: Text(l.dc2Change),
            ),
          ),
        ])),
      ];
    }

    final timeline = card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      head(l.dc2How, null),
      const SizedBox(height: 16),
      _Timeline(
        items: [
          (l.dc2Applied, dd.since == null ? '—' : fmt(dd.since!), 0),
          (l.dc2NextCol, fmt(dd.start), 1),
          (l.dc2LockedCol, fmt(dd.lockedUntil), 2),
        ],
      ),
    ]));

    final visits = ref.watch(ownerVisitsProvider(widget.rid)).valueOrNull ?? const [];
    final since30 = now.subtract(const Duration(days: 30));
    final byDow = List<int>.filled(7, 0);
    for (final v in visits.where((v) => v.counts && toJst(v.createdAt).isAfter(since30))) {
      byDow[toJst(v.createdAt).weekday % 7]++;
    }
    final maxN = byDow.fold<int>(1, (a, b) => b > a ? b : a);
    final chart = card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      head(l.dc2Chart, l.dc2Last30),
      const SizedBox(height: 14),
      SizedBox(
        height: 130,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final d in _weekOrder)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  Text('${byDow[d]}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Container(height: 8 + 80 * byDow[d] / maxN, decoration: BoxDecoration(color: r.discountDays.contains(d) ? T.pink : T.pinkM, borderRadius: BorderRadius.circular(8))),
                  const SizedBox(height: 4),
                  Text(dayNames(l, [d]), style: const TextStyle(fontSize: 11, color: T.rMut)),
                ]),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 8),
      Row(children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(l.rdDiscDay, style: const TextStyle(fontSize: 12, color: T.rMut)),
        const SizedBox(width: 16),
        Container(width: 10, height: 10, decoration: BoxDecoration(color: T.pinkM, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(l.rdOtherDay, style: const TextStyle(fontSize: 12, color: T.rMut)),
      ]),
    ]));

    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.ownerDiscount, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.5)),
      const SizedBox(height: 6),
      Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(l.dc2Sub, style: const TextStyle(color: T.rMut, fontSize: 13.5, height: 1.4))),
      current,
      ...middle,
      timeline,
      chart,
      if (r.status == 'approved' || r.status == 'paused')
        Container(
          margin: const EdgeInsets.only(top: 12),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
          child: Material(color: Colors.white, child: SwitchListTile(
            key: const Key('pauseSwitch'),
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            title: Text(l.pauseDiscounts, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            subtitle: Text(l.pauseHint, style: const TextStyle(color: T.rMut, fontSize: 12.5)),
            value: r.status == 'paused',
            activeThumbColor: Colors.white,
            activeTrackColor: T.pink,
            onChanged: (v) => ref.read(ownerServiceProvider).setPaused(widget.rid, v),
          )),
        ),
    ]);
  }
}

class _Timeline extends StatelessWidget {
  final List<(String, String, int)> items; // label, date, kind (0 filled, 1 ring, 2 grey)
  const _Timeline({required this.items});
  @override
  Widget build(BuildContext context) => Column(children: [
        SizedBox(
          height: 18,
          child: Stack(alignment: Alignment.center, children: [
            Positioned(left: 40, right: 40, child: Container(height: 2, color: T.track)),
            Row(children: [
              for (final it in items)
                Expanded(
                  child: Center(
                    child: Container(
                      width: it.$3 == 1 ? 18 : 14,
                      height: it.$3 == 1 ? 18 : 14,
                      decoration: BoxDecoration(
                        color: it.$3 == 0 ? T.pink : (it.$3 == 1 ? Colors.white : T.track),
                        shape: BoxShape.circle,
                        border: it.$3 == 1 ? Border.all(color: T.pink, width: 3) : null,
                      ),
                    ),
                  ),
                ),
            ]),
          ]),
        ),
        const SizedBox(height: 8),
        Row(children: [
          for (final it in items)
            Expanded(
              child: Column(children: [
                Text(it.$1, style: const TextStyle(fontSize: 12, color: T.rMut)),
                const SizedBox(height: 4),
                Text(it.$2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
              ]),
            ),
        ]),
      ]);
}

class _ConfirmSheet extends ConsumerWidget {
  final Map<int, int> picked;
  final DiscountDates dd;
  const _ConfirmSheet({required this.picked, required this.dd});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    String fmt(DateTime d) => DateFormat.MMMd(lang).format(d);
    final days = picked.keys.toList()..sort();
    Widget check(String t, {bool warn = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(color: warn ? T.warnL : T.okL, shape: BoxShape.circle),
              child: Icon(warn ? Icons.priority_high_rounded : Icons.check_rounded, size: 15, color: warn ? T.warn : T.ok),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(t, style: const TextStyle(fontSize: 14.5))),
          ]),
        );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: T.dotOff, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 18),
          Text(l.dc2SheetTitle, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.4)),
          const SizedBox(height: 14),
          Row(children: [
            for (var i = 0; i < days.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(16)),
                  child: Column(children: [
                    Text(dayNames(l, [days[i]]).toUpperCase(), style: const TextStyle(fontSize: 12, color: T.rMut, fontWeight: FontWeight.w800, letterSpacing: 1)),
                    Text('${picked[days[i]]}%', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: T.pink, letterSpacing: -1)),
                  ]),
                ),
              ),
            ],
          ]),
          const SizedBox(height: 12),
          check(l.dc2Chk1(fmt(dd.start))),
          check(l.dc2Chk2(fmt(dd.lastSchedule))),
          check(l.dc2Chk3(fmt(dd.start), fmt(dd.lockedUntil)), warn: true),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  key: const Key('dcBack'),
                  style: ElevatedButton.styleFrom(backgroundColor: T.bg, foregroundColor: T.ink, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l.back),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                key: const Key('dcConfirm'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 22), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                onPressed: () => Navigator.pop(context, true),
                child: Text(l.confirm),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

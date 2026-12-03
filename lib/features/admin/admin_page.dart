import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../services/admin_service.dart';

final adminServiceProvider = Provider<AdminService>((_) => AdminService());
final isAdminProvider = FutureProvider<bool>((_) => AdminService.isAdmin());
final pendingProvider = FutureProvider.autoDispose<List<PendingRestaurant>>((ref) => ref.watch(adminServiceProvider).pending());

String roleLabel(AppLocalizations l, String role) => switch (role) {
      'owner' => l.roleOwner,
      'manager' => l.roleManager,
      'representative' => l.roleRep,
      _ => '-',
    };

/// Admin only: applications waiting for approval.
class AdminPage extends ConsumerWidget {
  const AdminPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final list = ref.watch(pendingProvider);
    return PageScaffold(
      title: l.adminTitle,
      child: list.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(pendingProvider)),
        data: (items) => items.isEmpty
            ? EmptyState(icon: Icons.inbox_outlined, text: l.adminNone)
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _Card(items[i]),
              ),
      ),
    );
  }
}

class _Card extends ConsumerWidget {
  final PendingRestaurant p;
  const _Card(this.p);

  Widget _row(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 130, child: Text(a, style: const TextStyle(color: T.muted, fontSize: 13))),
          Expanded(child: Text(b.isEmpty ? '-' : b, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
        ]),
      );

  Future<void> _run(BuildContext context, WidgetRef ref, Future<void> Function() f) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await f();
      ref.invalidate(pendingProvider);
    } catch (e) {
      if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context)!;
    final c = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.adminReject),
        content: TextField(key: const Key('rejectReason'), controller: c, maxLength: 300, decoration: InputDecoration(labelText: l.adminReason)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: Text(l.adminReject)),
        ],
      ),
    );
    if (reason == null || reason.isEmpty || !context.mounted) return;
    await _run(context, ref, () => ref.read(adminServiceProvider).reject(p.rid, reason));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final dayNames = [l.days_0, l.days_1, l.days_2, l.days_3, l.days_4, l.days_5, l.days_6];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(p.nameJa, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        if (p.nameEn.isNotEmpty) Text(p.nameEn, style: const TextStyle(color: T.muted)),
        const SizedBox(height: 8),
        _row(l.addressLabel, p.address),
        _row(l.phoneShopLabel, p.phone),
        _row(l.categoryLabel, p.category),
        _row(l.secDiscount, '${p.percent}% · ${p.days.map((d) => dayNames[d]).join(', ')} · ¥${p.minPurchase}'),
        const Divider(height: 24),
        Text(l.stOwnership7, style: const TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        _row(l.roleLabel, roleLabel(l, p.ownerRole)),
        _row(l.bizNameLabel, p.businessName),
        _row(l.corpLabel, p.corporateNumber),
        const SizedBox(height: 8),
        if (p.licenseUrl.isEmpty)
          Text(l.adminNoLicense, style: const TextStyle(color: T.error, fontSize: 13))
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () => showDialog<void>(context: context, builder: (_) => Dialog(child: InteractiveViewer(child: Image.network(p.licenseUrl)))),
              child: Image.network(p.licenseUrl, height: 160, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
            ),
          ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: OutlinedButton(key: Key('reject_${p.rid}'), onPressed: () => _reject(context, ref), child: Text(l.adminReject))),
          const SizedBox(width: 10),
          Expanded(child: ElevatedButton(key: Key('approve_${p.rid}'), onPressed: () => _run(context, ref, () => ref.read(adminServiceProvider).approve(p.rid)), child: Text(l.adminApprove))),
        ]),
      ]),
    );
  }
}

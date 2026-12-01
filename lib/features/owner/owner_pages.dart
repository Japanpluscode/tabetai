import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../services/providers.dart';

/// Restaurant side. Tabs: Overview, Menu, Discount, Transactions, Reviews.
/// English-only labels here to keep the sample small; move them to the ARB files like the customer app.
class OwnerDashboard extends ConsumerStatefulWidget {
  const OwnerDashboard({super.key});
  @override
  ConsumerState<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends ConsumerState<OwnerDashboard> {
  String? _rid;

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    FirebaseFirestore.instance.collection('restaurants').where('ownerUid', isEqualTo: uid).limit(1).get().then((s) {
      if (s.docs.isNotEmpty && mounted) setState(() => _rid = s.docs.first.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_rid == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Restaurant'),
          bottom: const TabBar(isScrollable: true, tabs: [Tab(text: 'Overview'), Tab(text: 'Menu'), Tab(text: 'Discount'), Tab(text: 'Transactions'), Tab(text: 'Reviews')]),
        ),
        body: TabBarView(children: [
          _Overview(rid: _rid!),
          _MenuTab(rid: _rid!),
          _DiscountTab(rid: _rid!),
          _TxTab(rid: _rid!),
          _ReviewsTab(rid: _rid!),
        ]),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  final String rid;
  const _Overview({required this.rid});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('visits').where('rid', isEqualTo: rid).orderBy('createdAt', descending: true).limit(200).snapshots(),
        builder: (c, s) {
          final docs = s.data?.docs ?? [];
          final now = DateTime.now();
          final today = docs.where((d) {
            final t = (d['createdAt'] as Timestamp?)?.toDate();
            return t != null && t.year == now.year && t.month == now.month && t.day == now.day;
          }).length;
          final given = docs.fold<int>(0, (a, d) => a + ((d['discountAmount'] ?? 0) as num).toInt());
          final flagged = docs.where((d) => (d['flags'] as List?)?.isNotEmpty == true).length;
          Widget stat(String t, String v) => Expanded(child: AppCard(child: Column(children: [Text(v, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: T.orange)), Text(t, style: const TextStyle(fontSize: 12, color: T.mute))])));
          return ListView(padding: const EdgeInsets.all(16), children: [
            Row(children: [stat('Visits today', '$today'), const SizedBox(width: 8), stat('Discount given', yen(given))]),
            Row(children: [stat('Flagged', '$flagged'), const SizedBox(width: 8), stat('Visits (latest 200)', '${docs.length}')]),
            AppCard(child: Column(children: [
              const Text('Restaurant QR'),
              const SizedBox(height: 8),
              // Rotating QR: call function rotateQrSlot every 60 s and render the payload with a QR widget
              // (e.g. qr_flutter). A static printed QR is NOT accepted by the server.
              ElevatedButton(onPressed: () {}, child: const Text('Show QR')),
            ])),
          ]);
        },
      );
}

class _MenuTab extends StatelessWidget {
  final String rid;
  const _MenuTab({required this.rid});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('restaurants').doc(rid).collection('dishes').orderBy('order').snapshots(),
        builder: (c, s) => ListView(padding: const EdgeInsets.all(16), children: [
          for (final d in s.data?.docs ?? [])
            AppCard(child: Row(children: [Expanded(child: Text((d['name'] ?? '') as String)), Text(yen(((d['price'] ?? 0) as num)))])),
          // Free plan: the 7th dish shows the Premium upsell (rule B10). Add/edit forms write via a function.
        ]),
      );
}

class _DiscountTab extends ConsumerWidget {
  final String rid;
  const _DiscountTab({required this.rid});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(restaurantProvider(rid)).valueOrNull;
    if (r == null) return const Center(child: CircularProgressIndicator());
    return ListView(padding: const EdgeInsets.all(16), children: [
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${r.percent}% off', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: T.orange)),
        Text('Days: ${r.discountDays.join(', ')} (0 = Sunday)'),
        Text('Minimum purchase: ${yen(r.minPurchase)} (same on both days; change = function scheduleDiscountChange)'),
        const SizedBox(height: 8),
        const Text('A change is allowed once every 2 months and starts on the 1st of a month. Use function scheduleDiscountChange.', style: TextStyle(color: T.mute, fontSize: 12)),
      ])),
    ]);
  }
}

class _TxTab extends StatelessWidget {
  final String rid;
  const _TxTab({required this.rid});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('visits').where('rid', isEqualTo: rid).orderBy('createdAt', descending: true).limit(100).snapshots(),
        builder: (c, s) => ListView(padding: const EdgeInsets.all(16), children: [
          for (final d in s.data?.docs ?? [])
            AppCard(
              child: Row(children: [
                if ((d['flags'] as List?)?.isNotEmpty == true) const Padding(padding: EdgeInsets.only(right: 8), child: Icon(Icons.flag, color: T.red)),
                Expanded(child: Text('${yen(((d['billTotal'] ?? 0) as num))}  (${d['status']})')),
                // Edit amount / Cancel visit call editVisitAmount / cancelVisit (reason required).
                IconButton(icon: const Icon(Icons.edit), onPressed: () {}),
                IconButton(icon: const Icon(Icons.cancel_outlined), onPressed: () {}),
              ]),
            ),
        ]),
      );
}

class _ReviewsTab extends StatelessWidget {
  final String rid;
  const _ReviewsTab({required this.rid});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('ratings').where('rid', isEqualTo: rid).orderBy('createdAt', descending: true).limit(100).snapshots(),
        builder: (c, s) => ListView(padding: const EdgeInsets.all(16), children: [
          for (final d in s.data?.docs ?? [])
            AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [for (var i = 0; i < ((d['stars'] ?? 0) as num).toInt(); i++) const Icon(Icons.star_rounded, color: Colors.amber, size: 18)]),
              Text((d['comment'] ?? '') as String),
            ])),
        ]),
      );
}

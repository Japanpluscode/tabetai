import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/features/admin/admin_page.dart';
import 'package:tabetai/services/admin_service.dart';
import 'helpers/pump.dart';

class _FakeAdmin extends AdminService {
  final approved = <String>[];
  @override
  Future<List<PendingRestaurant>> pending() async => [
        const PendingRestaurant(
            rid: 'r1', nameJa: 'すし店', nameEn: 'Sushi Shop', category: 'Sushi', address: 'Tokyo 1-1', phone: '03', ownerRole: 'manager',
            businessName: 'Sushi KK', corporateNumber: '1234567890123', licenseUrl: '', percent: 20, minPurchase: 1000, days: [1, 4]),
      ];
  @override
  Future<void> approve(String rid) async => approved.add(rid);
}

void main() {
  testWidgets('admin sees the ownership details and can approve', (t) async {
    final fake = _FakeAdmin();
    await pumpRouted(t, const AdminPage(), overrides: [adminServiceProvider.overrideWithValue(fake)]);
    await t.pumpAndSettle();
    expect(find.text('Sushi KK'), findsOneWidget);
    expect(find.text('1234567890123'), findsOneWidget);
    expect(find.text('Manager'), findsOneWidget);
    expect(find.text('No licence photo uploaded.'), findsOneWidget);
    await t.ensureVisible(find.byKey(const Key('approve_r1')));
    await t.tap(find.byKey(const Key('approve_r1')));
    await t.pumpAndSettle();
    expect(fake.approved, ['r1']);
  });
}

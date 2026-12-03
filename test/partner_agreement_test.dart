import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/features/support/legal_pages.dart';
import 'helpers/pump.dart';

void main() {
  testWidgets('the partner agreement says the discount must be honoured', (t) async {
    await pumpRouted(t, const PartnerAgreementPage());
    await t.pumpAndSettle();
    final body = t.widget<Text>(find.byKey(const Key('partnerBody'))).data!;
    expect(body, contains('may not refuse'));
  });
}

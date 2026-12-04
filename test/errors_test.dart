import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/core/errors.dart';
import 'package:tabetai/l10n/app_localizations.dart';
import 'package:tabetai/models/models.dart';
import 'helpers/pump.dart';

const codes = [
  'WRONG_DAY', 'TOO_FAR', 'WEAK_GPS', 'MOCK_LOCATION', 'CLOSED', 'ALREADY_USED_TODAY', 'QR_EXPIRED',
  'QR_INVALID', 'BILL_DUPLICATE', 'SUSPENDED', 'SUBSCRIPTION_REQUIRED', 'BELOW_MINIMUM', 'NETWORK',
  'WRONG_CODE', 'TOO_MANY', 'DAILY_LIMIT', 'RATE_LIMITED', 'VISIT_OPEN', 'SELF_SCAN', 'VISIT_EXPIRED',
  'BILL_INVALID', 'BILL_UNREADABLE', 'AMOUNT_INVALID', 'NO_BILL_TOO_HIGH', 'DAY_CLOSED', 'INVALID_EMAIL', 'COUPON_INVALID', 'RATING_CLOSED', 'ALREADY_RATED',
  'REAUTH_REQUIRED', 'STAFF_LIMIT', 'ALREADY_REPLIED', 'ALREADY_REGISTERED',
];

Future<String> text(WidgetTester t, Object e, String lang) async {
  late String out;
  await pumpLocalized(t, Builder(builder: (c) {
    out = errorText(c, e);
    return const SizedBox();
  }), lang: lang);
  return out;
}

void main() {
  for (final lang in ['en', 'ja']) {
    testWidgets('every known code has its own message ($lang)', (t) async {
      final generic = await text(t, AppError('NOPE'), lang);
      final seen = <String>{};
      for (final c in codes) {
        final m = await text(t, AppError(c, {'days': [1, 4], 'name': 'Sushi Go'}), lang);
        expect(m, isNotEmpty, reason: c);
        expect(m, isNot(generic), reason: '$c must not fall back to generic');
        seen.add(m);
      }
      expect(seen.length, codes.length, reason: 'messages must be distinct');
    });

    testWidgets('unknown code and non-AppError use the generic message ($lang)', (t) async {
      final a = await text(t, AppError('SOMETHING_NEW'), lang);
      final b = await text(t, Exception('boom'), lang);
      expect(a, b);
    });
  }

  testWidgets('wrong-day message names the restaurant and both days (EN)', (t) async {
    final m = await text(t, AppError('WRONG_DAY', {'days': [1, 4], 'name': 'Sushi Go'}), 'en');
    expect(m, 'Sushi Go gives its discount on Mon / Thu. Come back then.');
  });

  testWidgets('wrong-day message in Japanese', (t) async {
    final m = await text(t, AppError('WRONG_DAY', {'days': [1, 4], 'name': '寿司'}), 'ja');
    expect(m, contains('寿司'));
    expect(m, contains('月'));
    expect(m, contains('木'));
  });

  testWidgets('dayNames wraps 7 to Sunday', (t) async {
    late String s;
    await pumpLocalized(t, Builder(builder: (c) {
      s = dayNames(AppLocalizations.of(c)!, [7, 6]);
      return const SizedBox();
    }));
    expect(s, 'Sun / Sat');
  });

  testWidgets('no raw server text is shown', (t) async {
    final m = await text(t, AppError('TOO_FAR', {'message': 'raw server text'}), 'en');
    expect(m, isNot(contains('raw server text')));
  });
}

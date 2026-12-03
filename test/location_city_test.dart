import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tabetai/core/cities.dart';
import 'package:tabetai/features/settings/location_page.dart';
import 'helpers/pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a GPS fix becomes the nearest known city', () {
    expect(nearestCity(35.66, 139.70), 'Tokyo');
    expect(nearestCity(34.70, 135.49), 'Osaka');
    expect(nearestCity(43.07, 141.34), 'Sapporo');
    expect(nearestCity(26.2, 127.7), 'Naha');
  });

  testWidgets('search narrows the list and a city can be chosen', (t) async {
    await pumpRouted(t, const LocationPage());
    await t.pumpAndSettle();
    expect(find.byKey(const Key('useCurrentCity')), findsOneWidget);
    await t.enterText(find.byKey(const Key('citySearch')), 'kyo');
    await t.pump();
    expect(find.byKey(const Key('city_Kyoto')), findsOneWidget);
    expect(find.byKey(const Key('city_Osaka')), findsNothing);
    await t.tap(find.byKey(const Key('city_Kyoto')));
    await t.pumpAndSettle();
    expect((await SharedPreferences.getInstance()).getString('city'), 'Kyoto');
  });

  testWidgets('a city that is not in the list can be typed', (t) async {
    await pumpRouted(t, const LocationPage());
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('citySearch')), 'Hakodate');
    await t.pump();
    await t.tap(find.byKey(const Key('useTyped')));
    await t.pumpAndSettle();
    expect((await SharedPreferences.getInstance()).getString('city'), 'Hakodate');
  });
}

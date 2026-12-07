import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/features/splash/splash_overlay.dart';
import 'helpers/pump.dart';

void main() {
  testWidgets('splash: the word tabetai appears letter by letter, then the screen fades away and stays gone', (t) async {
    SplashOverlay.reset();
    await pumpLocalized(t, const Stack(children: [Center(child: Text('APP')), Positioned.fill(child: SplashOverlay())]));
    expect(find.byKey(const Key('splash')), findsOneWidget);
    double opacityOf(String ch, int index) => t.widget<Opacity>(find.ancestor(of: find.text(ch).at(index), matching: find.byType(Opacity)).first).opacity;
    // start: letters not visible yet
    expect(opacityOf('t', 0), lessThan(.1));
    await t.pump(const Duration(milliseconds: 700));
    expect(opacityOf('t', 0), greaterThan(.9)); // the first letter is in
    await t.pump(const Duration(milliseconds: 800));
    for (final ch in ['a', 'b', 'e', 'i']) {
      expect(find.text(ch), findsWidgets);
    }
    expect(find.text('Eat more, pay less'), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('splash')), findsNothing);
    expect(find.text('APP'), findsOneWidget);
  });

  testWidgets('splash shows only once per app start', (t) async {
    await pumpLocalized(t, const Stack(children: [Center(child: Text('APP')), Positioned.fill(child: SplashOverlay())]));
    expect(find.byKey(const Key('splash')), findsNothing);
  });
}

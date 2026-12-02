import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/core/hours.dart';

void main() {
  test('closed days are left out, open days use HH:MM', () {
    final h = defaultHours();
    h[0].open = false;
    h[3] = DayHours(from: const TimeOfDay(hour: 9, minute: 5), to: const TimeOfDay(hour: 23, minute: 30));
    final m = hoursToMap(h);
    expect(m.containsKey('0'), false);
    expect(m['3'], [{'open': '09:05', 'close': '23:30'}]);
    expect(m.length, 6);
  });
  test('round trip', () {
    final h = defaultHours()..[2].open = false;
    final back = hoursFromMap(hoursToMap(h));
    expect(back[2].open, false);
    expect(back[1].open, true);
    expect(fmtTime(back[1].from), '11:00');
    expect(fmtTime(back[1].to), '22:00');
  });
  test('overnight hours are kept as typed', () {
    final h = defaultHours()..[5] = DayHours(from: const TimeOfDay(hour: 18, minute: 0), to: const TimeOfDay(hour: 2, minute: 0));
    expect(hoursToMap(h)['5'], [{'open': '18:00', 'close': '02:00'}]);
  });
  test('empty server hours (= always open) opens the editor with defaults', () {
    expect(hoursFromMap({}).every((d) => d.open), true);
  });
  test('all closed is detected, because the server would read {} as always open', () {
    final h = defaultHours();
    for (final d in h) {
      d.open = false;
    }
    expect(hasOpenDay(h), false);
    expect(hoursToMap(h), isEmpty);
    h[4].open = true;
    expect(hasOpenDay(h), true);
  });
}

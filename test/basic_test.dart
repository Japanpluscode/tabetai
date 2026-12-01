import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/core/widgets.dart';

void main() {
  test('yen formats with separators', () {
    expect(yen(0), '¥0');
    expect(yen(980), '¥980');
    expect(yen(12300), '¥12,300');
    expect(yen(1234567), '¥1,234,567');
  });

  test('discount math matches the server rule (floor)', () {
    int discount(int bill, int pct) => (bill * pct / 100).floor();
    expect(discount(2380, 20), 476);
    expect(discount(999, 15), 149);
  });
}

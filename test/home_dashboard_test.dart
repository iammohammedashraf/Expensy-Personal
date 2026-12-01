import 'package:expensy/widgets/home/home_dashboard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('layout parsing drops unknown ids, duplicates and illegal sizes', () {
    final l = parseHomeLayout(
        ['debts:s', 'debts:l', 'bogus:m', 'netWorth:s', 'cards:m']);
    expect(l.map((e) => e.id).toList(), ['debts', 'netWorth', 'cards']);
    expect(l[0].size, HomeSize.s);
    expect(l[1].size, HomeSize.l); // netWorth only supports full width
    expect(l[2].size, HomeSize.m);
  });

  test('empty layout falls back to the default; none-token yields empty', () {
    expect(parseHomeLayout([]).length, kDefaultHomeLayout.length);
    expect(parseHomeLayout(['none:l']), isEmpty);
    expect(parseHomeLayout([]).any((e) => e.id == 'cards'), isFalse);
  });
}

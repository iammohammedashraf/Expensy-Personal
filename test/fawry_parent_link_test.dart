import 'package:expensy/models/models.dart';
import 'package:expensy/widgets/shared_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('saved link wins over name matching for paylater accounts', () {
    final fawry = Account(id: 'a1', name: 'Fawry', type: 'wallet', balance: 0, colorValue: 0);
    final bank = Account(id: 'a2', name: 'CIB', type: 'bank', balance: 0, colorValue: 0);
    final plus = Account(
        id: 'a3', name: 'Fawry+', type: 'paylater', balance: 0, colorValue: 0, linkedAccountId: 'a2');
    final byName = Account(id: 'a4', name: 'Fawry+ Two', type: 'paylater', balance: 0, colorValue: 0);
    final m = accountChildrenByParent([fawry, bank, plus, byName]);
    expect(m['a2']!.map((a) => a.id), ['a3']);
    expect(m.containsKey('a1'), isFalse);
  });

  test('without a saved link the name still groups Fawry+ under Fawry', () {
    final fawry = Account(id: 'a1', name: 'Fawry', type: 'wallet', balance: 0, colorValue: 0);
    final plus = Account(id: 'a3', name: 'Fawry+', type: 'paylater', balance: 0, colorValue: 0);
    expect(accountChildrenByParent([fawry, plus])['a1']!.single.id, 'a3');
  });
}

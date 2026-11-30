import 'package:expensy/models/models.dart';
import 'package:expensy/widgets/shared_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Fawry+ child is hidden until the +1 chevron is tapped',
      (tester) async {
    final accts = [
      Account(id: 'f', name: 'Fawry', type: 'bank', balance: 68, colorValue: 0xFFE0B04F),
      Account(id: 'fp', name: 'Fawry+', type: 'paylater', balance: 0, colorValue: 0xFFE0B04F),
    ];
    String? sel = 'f';
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (c, set) => AccountCardPicker(
              accounts: accts, selectedId: sel, onSelected: (id) => set(() => sel = id)),
        ),
      ),
    ));
    expect(find.byKey(const Key('childAcc_fp')), findsNothing);
    await tester.tap(find.byKey(const Key('expandChildren_f')));
    await tester.pump();
    expect(find.byKey(const Key('childAcc_fp')), findsOneWidget);
    await tester.tap(find.byKey(const Key('childAcc_fp')));
    await tester.pump();
    expect(sel, 'fp');
    await tester.tap(find.byKey(const Key('expandChildren_f')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('childAcc_fp')), findsNothing);
  });
}

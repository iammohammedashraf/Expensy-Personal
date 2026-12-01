import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/utils/category_icon_catalog.dart';
import 'package:expensy/widgets/shared_widgets.dart';
import 'package:expensy/widgets/category_icon_picker.dart';

String lbl(int i) => i == 0 ? '' : kCategoryIconOptions[i - 1].label;

void main() {
  test('stored indexes of the original icons are unchanged', () {
    expect(kCategoryIconOptions[0].label, 'Bank');
    expect(kCategoryIconOptions[56].label, 'Subscription');
    expect(kCategoryIconOptions.length, greaterThan(180));
  });
  test('auto: name keywords', () {
    expect(lbl(suggestCategoryIconIndex('Engine oil')), 'Oil');
    expect(lbl(suggestCategoryIconIndex('Helmet')), 'Helmet');
    expect(lbl(suggestCategoryIconIndex('Internet bill')), anyOf('Internet', 'Router', 'Bill'));
    expect(lbl(suggestCategoryIconIndex('Fuel')), 'Gas');
    expect(lbl(suggestCategoryIconIndex('بنزين')), 'Gas');
  });
  test('auto: parent context and type fallback', () {
    // Unknown name under a Car parent still lands on a vehicle icon.
    final i = suggestCategoryIconIndex('Zzz', parentName: 'Car');
    expect(iconGroupAt(i - 1), kGroupTransport);
    expect(lbl(suggestCategoryIconIndex('Zzz', type: 'income')), 'Cash');
    expect(lbl(suggestCategoryIconIndex('Zzz', type: 'transfer')), 'Transfer');
    expect(suggestCategoryIconIndex('Zzz'), 0);
  });
  testWidgets('picker searches and returns an index', (t) async {
    int? got;
    await t.pumpWidget(MaterialApp(
        home: Builder(
            builder: (c) => TextButton(
                onPressed: () async => got = await showCategoryIconPicker(c,
                    selected: 1, color: Colors.teal, name: 'Fuel'),
                child: const Text('go')))));
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    expect(find.text('Finance & Bills'), findsOneWidget);
    await t.enterText(find.byKey(const Key('iconSearch')), 'helmet');
    await t.pumpAndSettle();
    expect(find.text('Transport & Vehicle'), findsOneWidget);
    expect(find.text('Finance & Bills'), findsNothing);
    await t.tap(find.byIcon(Icons.sports_motorsports_outlined));
    await t.pumpAndSettle();
    expect(lbl(got!), 'Helmet');
  });
}
